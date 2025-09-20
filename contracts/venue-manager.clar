;; Music Venue Management Smart Contract
;; Manages event booking, ticket sales, and venue capacity

;; Define constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-funds (err u103))
(define-constant err-capacity-exceeded (err u104))
(define-constant err-event-full (err u105))

;; Define data variables
(define-data-var next-event-id uint u1)
(define-data-var next-venue-id uint u1)

;; Define data structures
(define-map venues
  { venue-id: uint }
  {
    name: (string-ascii 100),
    capacity: uint,
    owner: principal,
    active: bool
  }
)

(define-map events
  { event-id: uint }
  {
    venue-id: uint,
    artist: (string-ascii 100),
    date: uint,
    ticket-price: uint,
    tickets-sold: uint,
    max-tickets: uint,
    active: bool
  }
)

(define-map tickets
  { ticket-id: uint }
  {
    event-id: uint,
    owner: principal,
    price-paid: uint
  }
)

(define-map user-tickets
  { user: principal, event-id: uint }
  { ticket-count: uint }
)

(define-data-var next-ticket-id uint u1)

;; Register a new venue
(define-public (register-venue (name (string-ascii 100)) (capacity uint))
  (let ((venue-id (var-get next-venue-id)))
    (map-set venues
      { venue-id: venue-id }
      {
        name: name,
        capacity: capacity,
        owner: tx-sender,
        active: true
      }
    )
    (var-set next-venue-id (+ venue-id u1))
    (ok venue-id)
  )
)

;; Create a new event
(define-public (create-event (venue-id uint) (artist (string-ascii 100)) (date uint) (ticket-price uint) (max-tickets uint))
  (let ((event-id (var-get next-event-id))
        (venue (unwrap! (map-get? venues { venue-id: venue-id }) err-not-found)))
    (asserts! (is-eq (get owner venue) tx-sender) err-owner-only)
    (asserts! (<= max-tickets (get capacity venue)) err-capacity-exceeded)
    (map-set events
      { event-id: event-id }
      {
        venue-id: venue-id,
        artist: artist,
        date: date,
        ticket-price: ticket-price,
        tickets-sold: u0,
        max-tickets: max-tickets,
        active: true
      }
    )
    (var-set next-event-id (+ event-id u1))
    (ok event-id)
  )
)

;; Purchase tickets
(define-public (purchase-ticket (event-id uint) (quantity uint))
  (let ((event (unwrap! (map-get? events { event-id: event-id }) err-not-found))
        (total-cost (* (get ticket-price event) quantity))
        (current-sold (get tickets-sold event))
        (user-current-tickets (default-to u0 (get ticket-count (map-get? user-tickets { user: tx-sender, event-id: event-id })))))
    (asserts! (get active event) err-not-found)
    (asserts! (<= (+ current-sold quantity) (get max-tickets event)) err-event-full)
    ;; Update event tickets sold
    (map-set events
      { event-id: event-id }
      (merge event { tickets-sold: (+ current-sold quantity) })
    )
    ;; Update user ticket count
    (map-set user-tickets
      { user: tx-sender, event-id: event-id }
      { ticket-count: (+ user-current-tickets quantity) }
    )
    (ok quantity)
  )
)

;; Get venue information
(define-read-only (get-venue (venue-id uint))
  (map-get? venues { venue-id: venue-id })
)

;; Get event information
(define-read-only (get-event (event-id uint))
  (map-get? events { event-id: event-id })
)

;; Get user ticket count for an event
(define-read-only (get-user-tickets (user principal) (event-id uint))
  (default-to u0 (get ticket-count (map-get? user-tickets { user: user, event-id: event-id })))
)

;; Get total venues registered
(define-read-only (get-total-venues)
  (- (var-get next-venue-id) u1)
)

;; Get total events created
(define-read-only (get-total-events)
  (- (var-get next-event-id) u1)
)


;; title: venue-manager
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

