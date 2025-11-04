;; Services Coordinator Contract
;; Manages immigrant services directory with provider registration, credential verification,
;; service matching, appointment coordination, and outcome tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-not-verified (err u105))
(define-constant err-capacity-exceeded (err u106))
(define-constant err-invalid-rating (err u107))
(define-constant err-service-not-active (err u108))
(define-constant err-already-completed (err u109))

;; Service Categories
(define-constant category-legal u1)
(define-constant category-education u2)
(define-constant category-employment u3)
(define-constant category-healthcare u4)
(define-constant category-housing u5)

;; Status Constants
(define-constant status-pending u0)
(define-constant status-active u1)
(define-constant status-completed u2)
(define-constant status-cancelled u3)

;; Data Variables
(define-data-var provider-id-nonce uint u0)
(define-data-var service-request-nonce uint u0)
(define-data-var appointment-nonce uint u0)

;; Provider Data Structure
(define-map providers
  { provider-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    category: uint,
    verified: bool,
    active: bool,
    capacity: uint,
    current-load: uint,
    total-services: uint,
    rating-sum: uint,
    rating-count: uint,
    registration-height: uint
  }
)

;; Service Request Data Structure
(define-map service-requests
  { request-id: uint }
  {
    client: principal,
    category: uint,
    provider-id: uint,
    status: uint,
    created-height: uint,
    completed-height: uint,
    outcome-recorded: bool
  }
)

;; Appointment Data Structure
(define-map appointments
  { appointment-id: uint }
  {
    request-id: uint,
    provider-id: uint,
    client: principal,
    scheduled-block: uint,
    status: uint,
    created-height: uint
  }
)

;; Service Outcomes
(define-map service-outcomes
  { request-id: uint }
  {
    success: bool,
    rating: uint,
    feedback-hash: (buff 32),
    recorded-height: uint
  }
)

;; Provider lookup by principal
(define-map provider-principals
  { owner: principal }
  { provider-id: uint }
)

;; Admin list
(define-map admins
  { admin: principal }
  { authorized: bool }
)

;; Initialize contract owner as admin
(map-set admins { admin: contract-owner } { authorized: true })

;; Read-only functions

(define-read-only (get-provider (provider-id uint))
  (map-get? providers { provider-id: provider-id })
)

(define-read-only (get-provider-by-principal (owner principal))
  (match (map-get? provider-principals { owner: owner })
    provider-data (map-get? providers { provider-id: (get provider-id provider-data) })
    none
  )
)

(define-read-only (get-service-request (request-id uint))
  (map-get? service-requests { request-id: request-id })
)

(define-read-only (get-appointment (appointment-id uint))
  (map-get? appointments { appointment-id: appointment-id })
)

(define-read-only (get-service-outcome (request-id uint))
  (map-get? service-outcomes { request-id: request-id })
)

(define-read-only (get-provider-rating (provider-id uint))
  (match (map-get? providers { provider-id: provider-id })
    provider
      (if (> (get rating-count provider) u0)
        (ok (/ (get rating-sum provider) (get rating-count provider)))
        (ok u0)
      )
    (err err-not-found)
  )
)

(define-read-only (is-admin (address principal))
  (default-to false (get authorized (map-get? admins { admin: address })))
)

(define-read-only (get-provider-capacity-available (provider-id uint))
  (match (map-get? providers { provider-id: provider-id })
    provider
      (ok (- (get capacity provider) (get current-load provider)))
    (err err-not-found)
  )
)

;; Public functions

;; Provider Management

(define-public (register-provider (name (string-ascii 100)) (category uint) (capacity uint))
  (let
    (
      (new-provider-id (+ (var-get provider-id-nonce) u1))
    )
    (asserts! (is-none (map-get? provider-principals { owner: tx-sender })) err-already-exists)
    (asserts! (and (>= category category-legal) (<= category category-housing)) err-invalid-status)
    (asserts! (> capacity u0) err-invalid-status)
    
    (map-set providers
      { provider-id: new-provider-id }
      {
        owner: tx-sender,
        name: name,
        category: category,
        verified: false,
        active: false,
        capacity: capacity,
        current-load: u0,
        total-services: u0,
        rating-sum: u0,
        rating-count: u0,
        registration-height: block-height
      }
    )
    
    (map-set provider-principals
      { owner: tx-sender }
      { provider-id: new-provider-id }
    )
    
    (var-set provider-id-nonce new-provider-id)
    (ok new-provider-id)
  )
)

(define-public (verify-provider (provider-id uint))
  (let
    (
      (provider (unwrap! (map-get? providers { provider-id: provider-id }) err-not-found))
    )
    (asserts! (is-admin tx-sender) err-owner-only)
    (asserts! (not (get verified provider)) err-already-exists)
    
    (map-set providers
      { provider-id: provider-id }
      (merge provider { verified: true, active: true })
    )
    (ok true)
  )
)

(define-public (update-provider-status (provider-id uint) (active bool))
  (let
    (
      (provider (unwrap! (map-get? providers { provider-id: provider-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender (get owner provider)) (is-admin tx-sender)) err-unauthorized)
    (asserts! (get verified provider) err-not-verified)
    
    (map-set providers
      { provider-id: provider-id }
      (merge provider { active: active })
    )
    (ok true)
  )
)

(define-public (update-provider-capacity (provider-id uint) (new-capacity uint))
  (let
    (
      (provider (unwrap! (map-get? providers { provider-id: provider-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner provider)) err-unauthorized)
    (asserts! (>= new-capacity (get current-load provider)) err-capacity-exceeded)
    
    (map-set providers
      { provider-id: provider-id }
      (merge provider { capacity: new-capacity })
    )
    (ok true)
  )
)

;; Service Request Management

(define-public (request-service (category uint))
  (let
    (
      (new-request-id (+ (var-get service-request-nonce) u1))
    )
    (asserts! (and (>= category category-legal) (<= category category-housing)) err-invalid-status)
    
    (map-set service-requests
      { request-id: new-request-id }
      {
        client: tx-sender,
        category: category,
        provider-id: u0,
        status: status-pending,
        created-height: block-height,
        completed-height: u0,
        outcome-recorded: false
      }
    )
    
    (var-set service-request-nonce new-request-id)
    (ok new-request-id)
  )
)

(define-public (match-service-to-provider (request-id uint) (provider-id uint))
  (let
    (
      (request (unwrap! (map-get? service-requests { request-id: request-id }) err-not-found))
      (provider (unwrap! (map-get? providers { provider-id: provider-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender (get client request)) (is-admin tx-sender)) err-unauthorized)
    (asserts! (is-eq (get status request) status-pending) err-invalid-status)
    (asserts! (get verified provider) err-not-verified)
    (asserts! (get active provider) err-service-not-active)
    (asserts! (is-eq (get category request) (get category provider)) err-invalid-status)
    (asserts! (< (get current-load provider) (get capacity provider)) err-capacity-exceeded)
    
    (map-set service-requests
      { request-id: request-id }
      (merge request { provider-id: provider-id, status: status-active })
    )
    
    (map-set providers
      { provider-id: provider-id }
      (merge provider { current-load: (+ (get current-load provider) u1) })
    )
    
    (ok true)
  )
)

;; Appointment Management

(define-public (book-appointment (request-id uint) (scheduled-block uint))
  (let
    (
      (request (unwrap! (map-get? service-requests { request-id: request-id }) err-not-found))
      (new-appointment-id (+ (var-get appointment-nonce) u1))
    )
    (asserts! (is-eq tx-sender (get client request)) err-unauthorized)
    (asserts! (is-eq (get status request) status-active) err-invalid-status)
    (asserts! (> (get provider-id request) u0) err-not-found)
    (asserts! (> scheduled-block block-height) err-invalid-status)
    
    (map-set appointments
      { appointment-id: new-appointment-id }
      {
        request-id: request-id,
        provider-id: (get provider-id request),
        client: tx-sender,
        scheduled-block: scheduled-block,
        status: status-active,
        created-height: block-height
      }
    )
    
    (var-set appointment-nonce new-appointment-id)
    (ok new-appointment-id)
  )
)

(define-public (complete-service (request-id uint))
  (let
    (
      (request (unwrap! (map-get? service-requests { request-id: request-id }) err-not-found))
      (provider (unwrap! (map-get? providers { provider-id: (get provider-id request) }) err-not-found))
    )
    (asserts! (or 
      (is-eq tx-sender (get client request))
      (is-eq tx-sender (get owner provider))
      (is-admin tx-sender)
    ) err-unauthorized)
    (asserts! (is-eq (get status request) status-active) err-invalid-status)
    (asserts! (not (get outcome-recorded request)) err-already-completed)
    
    (map-set service-requests
      { request-id: request-id }
      (merge request { 
        status: status-completed,
        completed-height: block-height
      })
    )
    
    (map-set providers
      { provider-id: (get provider-id request) }
      (merge provider { 
        current-load: (- (get current-load provider) u1),
        total-services: (+ (get total-services provider) u1)
      })
    )
    
    (ok true)
  )
)

;; Outcome Tracking

(define-public (record-outcome (request-id uint) (success bool) (rating uint) (feedback-hash (buff 32)))
  (let
    (
      (request (unwrap! (map-get? service-requests { request-id: request-id }) err-not-found))
      (provider (unwrap! (map-get? providers { provider-id: (get provider-id request) }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get client request)) err-unauthorized)
    (asserts! (is-eq (get status request) status-completed) err-invalid-status)
    (asserts! (not (get outcome-recorded request)) err-already-completed)
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-rating)
    
    (map-set service-outcomes
      { request-id: request-id }
      {
        success: success,
        rating: rating,
        feedback-hash: feedback-hash,
        recorded-height: block-height
      }
    )
    
    (map-set service-requests
      { request-id: request-id }
      (merge request { outcome-recorded: true })
    )
    
    (map-set providers
      { provider-id: (get provider-id request) }
      (merge provider {
        rating-sum: (+ (get rating-sum provider) rating),
        rating-count: (+ (get rating-count provider) u1)
      })
    )
    
    (ok true)
  )
)

;; Admin functions

(define-public (add-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set admins { admin: new-admin } { authorized: true }))
  )
)

(define-public (remove-admin (admin-to-remove principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-eq admin-to-remove contract-owner)) err-unauthorized)
    (ok (map-set admins { admin: admin-to-remove } { authorized: false }))
  )
)

(define-public (cancel-service-request (request-id uint))
  (let
    (
      (request (unwrap! (map-get? service-requests { request-id: request-id }) err-not-found))
      (provider-id (get provider-id request))
    )
    (asserts! (or 
      (is-eq tx-sender (get client request))
      (is-admin tx-sender)
    ) err-unauthorized)
    (asserts! (not (is-eq (get status request) status-completed)) err-already-completed)
    
    (map-set service-requests
      { request-id: request-id }
      (merge request { status: status-cancelled })
    )
    
    (if (and (> provider-id u0) (is-eq (get status request) status-active))
      (match (map-get? providers { provider-id: provider-id })
        provider (map-set providers
          { provider-id: provider-id }
          (merge provider { current-load: (- (get current-load provider) u1) })
        )
        false
      )
      true
    )
    
    (ok true)
  )
)


;; title: services-coordinator
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

