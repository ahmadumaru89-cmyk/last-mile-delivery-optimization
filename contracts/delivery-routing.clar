;; Last-Mile Delivery Routing Platform
;; Manages delivery scheduling, driver assignments, route optimization, and customer communication

(define-constant contract-owner tx-sender)
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-assigned (err u103))
(define-constant err-invalid-status (err u104))

(define-data-var delivery-id-nonce uint u0)

(define-map deliveries
  { delivery-id: uint }
  {
    customer: principal,
    delivery-address: (string-utf8 200),
    scheduled-time: uint,
    status: (string-ascii 20),
    priority-level: uint,
    driver: (optional principal),
    created-at: uint
  }
)

(define-map routes
  { route-id: uint }
  {
    driver: principal,
    route-date: uint,
    optimized-sequence: (list 10 uint),
    total-stops: uint,
    status: (string-ascii 20)
  }
)

(define-map driver-assignments
  { driver: principal, delivery-id: uint }
  {
    assigned-at: uint,
    estimated-arrival: uint,
    actual-arrival: (optional uint)
  }
)

(define-map customer-notifications
  { delivery-id: uint }
  {
    notification-sent: bool,
    message: (string-utf8 300),
    sent-at: uint
  }
)

(define-public (schedule-delivery (customer principal) (delivery-address (string-utf8 200)) (scheduled-time uint) (priority uint))
  (let
    (
      (new-delivery-id (+ (var-get delivery-id-nonce) u1))
    )
    (map-set deliveries
      { delivery-id: new-delivery-id }
      {
        customer: customer,
        delivery-address: delivery-address,
        scheduled-time: scheduled-time,
        status: "scheduled",
        priority-level: priority,
        driver: none,
        created-at: burn-block-height
      }
    )
    (var-set delivery-id-nonce new-delivery-id)
    (ok new-delivery-id)
  )
)

(define-public (assign-driver (delivery-id uint) (driver principal) (estimated-arrival uint))
  (let
    (
      (delivery (unwrap! (map-get? deliveries { delivery-id: delivery-id }) err-not-found))
    )
    (asserts! (is-eq (get status delivery) "scheduled") err-invalid-status)
    (map-set deliveries
      { delivery-id: delivery-id }
      (merge delivery {
        driver: (some driver),
        status: "assigned"
      })
    )
    (map-set driver-assignments
      { driver: driver, delivery-id: delivery-id }
      {
        assigned-at: burn-block-height,
        estimated-arrival: estimated-arrival,
        actual-arrival: none
      }
    )
    (ok true)
  )
)

(define-public (optimize-route (route-id uint) (driver principal) (route-date uint) (delivery-sequence (list 10 uint)))
  (let
    (
      (stop-count (len delivery-sequence))
    )
    (map-set routes
      { route-id: route-id }
      {
        driver: driver,
        route-date: route-date,
        optimized-sequence: delivery-sequence,
        total-stops: stop-count,
        status: "active"
      }
    )
    (ok true)
  )
)

(define-public (update-delivery-status (delivery-id uint) (new-status (string-ascii 20)))
  (let
    (
      (delivery (unwrap! (map-get? deliveries { delivery-id: delivery-id }) err-not-found))
    )
    (asserts! (is-some (get driver delivery)) err-unauthorized)
    (map-set deliveries
      { delivery-id: delivery-id }
      (merge delivery { status: new-status })
    )
    (ok true)
  )
)

(define-public (send-customer-notification (delivery-id uint) (message (string-utf8 300)))
  (let
    (
      (delivery (unwrap! (map-get? deliveries { delivery-id: delivery-id }) err-not-found))
    )
    (map-set customer-notifications
      { delivery-id: delivery-id }
      {
        notification-sent: true,
        message: message,
        sent-at: burn-block-height
      }
    )
    (ok true)
  )
)

(define-read-only (get-delivery (delivery-id uint))
  (ok (map-get? deliveries { delivery-id: delivery-id }))
)

(define-read-only (get-route (route-id uint))
  (ok (map-get? routes { route-id: route-id }))
)

(define-read-only (get-driver-assignment (driver principal) (delivery-id uint))
  (ok (map-get? driver-assignments { driver: driver, delivery-id: delivery-id }))
)

(define-read-only (get-notification (delivery-id uint))
  (ok (map-get? customer-notifications { delivery-id: delivery-id }))
)

