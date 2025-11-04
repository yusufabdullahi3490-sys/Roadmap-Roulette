;; dependency-dealer
;; Draws blockers from a shuffled deck - A decentralized dependency and blocker management system

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-BLOCKER-NOT-FOUND (err u201))
(define-constant ERR-INVALID-BLOCKER (err u202))
(define-constant ERR-ALREADY-RESOLVED (err u203))
(define-constant ERR-NO-BLOCKERS (err u204))
(define-constant ERR-INVALID-SEVERITY (err u205))
(define-constant ERR-DECK-EMPTY (err u206))
(define-constant MAX-BLOCKERS u100)

;; Data Variables
(define-data-var blocker-counter uint u0)
(define-data-var deal-counter uint u0)
(define-data-var active-blockers uint u0)
(define-data-var last-shuffle-block uint u0)
(define-data-var deck-shuffled bool false)

;; Data Maps
(define-map blockers
  uint
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    creator: principal,
    assigned-to: (optional principal),
    severity: uint,
    status: (string-ascii 20),
    created-at: uint,
    resolved-at: (optional uint),
    deck-position: uint,
    estimated-hours: uint,
    dependencies: (list 10 uint)
  }
)

(define-map user-blockers
  principal
  (list 50 uint)
)

(define-map deal-history
  uint
  {
    blocker-id: uint,
    dealt-to: principal,
    dealt-at: uint,
    block-height: uint
  }
)

(define-map blocker-resolution-stats
  principal
  {
    total-resolved: uint,
    total-assigned: uint,
    resolution-rate: uint,
    avg-resolution-time: uint
  }
)

(define-map deck-state
  uint
  {
    is-active: bool,
    drawn: bool
  }
)

;; Private Functions
(define-private (generate-random-position (seed uint))
  (let
    (
      (combined (+ seed (var-get deal-counter) (var-get blocker-counter)))
    )
    combined
  )
)

(define-private (calculate-resolution-rate (resolved uint) (assigned uint))
  (if (is-eq assigned u0)
    u0
    (/ (* resolved u100) assigned)
  )
)

(define-private (update-deck-position (blocker-id uint) (new-position uint))
  (let
    (
      (blocker-data (unwrap! (map-get? blockers blocker-id) false))
    )
    (map-set blockers
      blocker-id
      (merge blocker-data { deck-position: new-position })
    )
    true
  )
)

(define-private (mark-card-drawn (blocker-id uint))
  (begin
    (map-set deck-state
      blocker-id
      { is-active: true, drawn: true }
    )
    true
  )
)

;; Public Functions

;; Add a blocker to the deck
(define-public (add-blocker (title (string-ascii 100)) (description (string-ascii 500)) (severity uint) (estimated-hours uint))
  (let
    (
      (blocker-id (+ (var-get blocker-counter) u1))
      (current-blockers (var-get active-blockers))
    )
    (asserts! (< current-blockers MAX-BLOCKERS) ERR-INVALID-BLOCKER)
    (asserts! (and (>= severity u1) (<= severity u5)) ERR-INVALID-SEVERITY)
    (asserts! (> estimated-hours u0) ERR-INVALID-BLOCKER)
    
    (map-set blockers
      blocker-id
      {
        title: title,
        description: description,
        creator: tx-sender,
        assigned-to: none,
        severity: severity,
        status: "pending",
        created-at: stacks-block-height,
        resolved-at: none,
        deck-position: blocker-id,
        estimated-hours: estimated-hours,
        dependencies: (list)
      }
    )
    
    (map-set deck-state
      blocker-id
      { is-active: true, drawn: false }
    )
    
    (var-set blocker-counter blocker-id)
    (var-set active-blockers (+ current-blockers u1))
    (var-set deck-shuffled false)
    
    (ok blocker-id)
  )
)

;; Shuffle the deck
(define-public (shuffle-deck)
  (let
    (
      (total (var-get active-blockers))
    )
    (asserts! (> total u0) ERR-NO-BLOCKERS)
    
    (var-set deck-shuffled true)
    (var-set last-shuffle-block stacks-block-height)
    
    (ok true)
  )
)

;; Deal a blocker to a user
(define-public (deal-blocker (user principal))
  (let
    (
      (deal-id (+ (var-get deal-counter) u1))
      (random-id (+ (mod (generate-random-position deal-id) (var-get blocker-counter)) u1))
      (blocker-data (unwrap! (map-get? blockers random-id) ERR-BLOCKER-NOT-FOUND))
    )
    (asserts! (var-get deck-shuffled) ERR-NO-BLOCKERS)
    (asserts! (is-eq (get status blocker-data) "pending") ERR-ALREADY-RESOLVED)
    
    ;; Update blocker with assignment
    (map-set blockers
      random-id
      (merge blocker-data { 
        assigned-to: (some user),
        status: "assigned"
      })
    )
    
    ;; Mark as drawn from deck
    (mark-card-drawn random-id)
    
    ;; Record deal history
    (map-set deal-history
      deal-id
      {
        blocker-id: random-id,
        dealt-to: user,
        dealt-at: stacks-block-height,
        block-height: stacks-block-height
      }
    )
    
    (var-set deal-counter deal-id)
    
    ;; Update user stats
    (let
      (
        (user-stats (default-to 
          { total-resolved: u0, total-assigned: u0, resolution-rate: u0, avg-resolution-time: u0 }
          (map-get? blocker-resolution-stats user)
        ))
      )
      (map-set blocker-resolution-stats
        user
        (merge user-stats { total-assigned: (+ (get total-assigned user-stats) u1) })
      )
    )
    
    (ok random-id)
  )
)

;; Resolve a blocker
(define-public (resolve-blocker (blocker-id uint))
  (let
    (
      (blocker-data (unwrap! (map-get? blockers blocker-id) ERR-BLOCKER-NOT-FOUND))
      (assigned-user (unwrap! (get assigned-to blocker-data) ERR-NOT-AUTHORIZED))
    )
    (asserts! (is-eq assigned-user tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-eq (get status blocker-data) "resolved")) ERR-ALREADY-RESOLVED)
    
    (map-set blockers
      blocker-id
      (merge blocker-data { 
        status: "resolved",
        resolved-at: (some stacks-block-height)
      })
    )
    
    (var-set active-blockers (- (var-get active-blockers) u1))
    
    ;; Update user resolution stats
    (let
      (
        (user-stats (default-to 
          { total-resolved: u0, total-assigned: u0, resolution-rate: u0, avg-resolution-time: u0 }
          (map-get? blocker-resolution-stats tx-sender)
        ))
        (new-resolved (+ (get total-resolved user-stats) u1))
        (resolution-time (- stacks-block-height (get created-at blocker-data)))
      )
      (map-set blocker-resolution-stats
        tx-sender
        {
          total-resolved: new-resolved,
          total-assigned: (get total-assigned user-stats),
          resolution-rate: (calculate-resolution-rate new-resolved (get total-assigned user-stats)),
          avg-resolution-time: resolution-time
        }
      )
    )
    
    (ok true)
  )
)

;; Update blocker severity
(define-public (update-blocker-severity (blocker-id uint) (new-severity uint))
  (let
    (
      (blocker-data (unwrap! (map-get? blockers blocker-id) ERR-BLOCKER-NOT-FOUND))
    )
    (asserts! (is-eq (get creator blocker-data) tx-sender) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= new-severity u1) (<= new-severity u5)) ERR-INVALID-SEVERITY)
    
    (map-set blockers
      blocker-id
      (merge blocker-data { severity: new-severity })
    )
    (ok true)
  )
)

;; Add dependency to blocker
(define-public (add-dependency (blocker-id uint) (dependency-id uint))
  (let
    (
      (blocker-data (unwrap! (map-get? blockers blocker-id) ERR-BLOCKER-NOT-FOUND))
      (current-deps (get dependencies blocker-data))
    )
    (asserts! (is-eq (get creator blocker-data) tx-sender) ERR-NOT-AUTHORIZED)
    
    (map-set blockers
      blocker-id
      (merge blocker-data { 
        dependencies: (unwrap! (as-max-len? (append current-deps dependency-id) u10) ERR-INVALID-BLOCKER)
      })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get blocker details
(define-read-only (get-blocker (blocker-id uint))
  (map-get? blockers blocker-id)
)

;; Get active blockers count
(define-read-only (get-active-blockers)
  (ok (var-get active-blockers))
)

;; Get deal count
(define-read-only (get-deal-count)
  (ok (var-get deal-counter))
)

;; Get deal history
(define-read-only (get-deal-history (deal-id uint))
  (map-get? deal-history deal-id)
)

;; Get user resolution stats
(define-read-only (get-user-stats (user principal))
  (map-get? blocker-resolution-stats user)
)

;; Check if deck is shuffled
(define-read-only (is-deck-shuffled)
  (ok (var-get deck-shuffled))
)

;; Get last shuffle block
(define-read-only (get-last-shuffle-block)
  (ok (var-get last-shuffle-block))
)

;; Get card state in deck
(define-read-only (get-card-state (blocker-id uint))
  (map-get? deck-state blocker-id)
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok CONTRACT-OWNER)
)

;; title: dependency-dealer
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

