;; Elevator Inspection Coordinator Smart Contract
;; Schedule annual inspections, coordinate required repairs, track permit status,
;; ensure code compliance, and maintain certificates

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-not-authorized (err u100))
(define-constant err-elevator-not-found (err u101))
(define-constant err-inspection-not-found (err u102))
(define-constant err-invalid-input (err u103))
(define-constant err-inspector-not-certified (err u104))
(define-constant err-permit-expired (err u105))
(define-constant err-repair-not-found (err u106))
(define-constant err-building-not-found (err u107))

;; Priority levels
(define-constant priority-low u1)
(define-constant priority-medium u2)
(define-constant priority-high u3)
(define-constant priority-critical u4)

;; Inspection status
(define-constant status-scheduled u1)
(define-constant status-in-progress u2)
(define-constant status-completed u3)
(define-constant status-failed u4)

;; Data Variables
(define-data-var elevator-counter uint u0)
(define-data-var inspection-counter uint u0)
(define-data-var repair-counter uint u0)
(define-data-var permit-counter uint u0)
(define-data-var inspection-validity-period uint u8760) ;; blocks (~1 year)

;; Data Maps

;; Building owners
(define-map building-owners
  principal
  {
    owner-name: (string-ascii 100),
    buildings-count: uint,
    registered-at: uint,
    active: bool
  }
)

;; Certified inspectors
(define-map certified-inspectors
  principal
  {
    inspector-name: (string-ascii 100),
    certification-number: (string-ascii 50),
    specialty: (string-ascii 50),
    certified: bool,
    cert-expiry: uint
  }
)

;; Elevator registry
(define-map elevators
  uint
  {
    building-owner: principal,
    building-address: (string-ascii 200),
    elevator-id: (string-ascii 50),
    capacity: uint,
    installation-date: uint,
    last-inspection: uint,
    next-inspection-due: uint,
    operational: bool,
    permit-valid: bool
  }
)

;; Inspection records
(define-map inspections
  uint
  {
    elevator-id: uint,
    inspector: principal,
    inspection-date: uint,
    status: uint,
    passed: bool,
    deficiencies-count: uint,
    notes: (string-ascii 500),
    completed-at: uint
  }
)

;; Repair work orders
(define-map repairs
  uint
  {
    elevator-id: uint,
    inspection-id: uint,
    deficiency: (string-ascii 300),
    priority: uint,
    contractor: (optional principal),
    created-at: uint,
    completed: bool,
    completed-at: uint,
    verified: bool
  }
)

;; Operating permits
(define-map permits
  uint
  {
    elevator-id: uint,
    permit-number: (string-ascii 50),
    issue-date: uint,
    expiry-date: uint,
    valid: bool,
    inspection-id: uint
  }
)

;; Qualified contractors
(define-map contractors
  principal
  {
    contractor-name: (string-ascii 100),
    license-number: (string-ascii 50),
    qualified: bool,
    active-repairs: uint
  }
)

;; Public Functions

;; Register building owner
(define-public (register-building-owner (owner principal) (name (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
    (ok (map-set building-owners owner {
      owner-name: name,
      buildings-count: u0,
      registered-at: block-height,
      active: true
    }))
  )
)

;; Certify inspector
(define-public (certify-inspector 
    (inspector principal)
    (name (string-ascii 100))
    (cert-number (string-ascii 50))
    (specialty (string-ascii 50))
    (expiry uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
    (ok (map-set certified-inspectors inspector {
      inspector-name: name,
      certification-number: cert-number,
      specialty: specialty,
      certified: true,
      cert-expiry: expiry
    }))
  )
)

;; Register contractor
(define-public (register-contractor
    (contractor principal)
    (name (string-ascii 100))
    (license (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
    (ok (map-set contractors contractor {
      contractor-name: name,
      license-number: license,
      qualified: true,
      active-repairs: u0
    }))
  )
)

;; Register elevator
(define-public (register-elevator
    (building-address (string-ascii 200))
    (elevator-id (string-ascii 50))
    (capacity uint)
    (installation-date uint))
  (let
    (
      (new-elevator-id (+ (var-get elevator-counter) u1))
      (owner-data (unwrap! (map-get? building-owners tx-sender) err-not-authorized))
    )
    (asserts! (get active owner-data) err-not-authorized)
    (asserts! (> capacity u0) err-invalid-input)
    
    (map-set elevators new-elevator-id {
      building-owner: tx-sender,
      building-address: building-address,
      elevator-id: elevator-id,
      capacity: capacity,
      installation-date: installation-date,
      last-inspection: u0,
      next-inspection-due: (+ block-height (var-get inspection-validity-period)),
      operational: true,
      permit-valid: false
    })
    
    (map-set building-owners tx-sender
      (merge owner-data { buildings-count: (+ (get buildings-count owner-data) u1) }))
    
    (var-set elevator-counter new-elevator-id)
    (ok new-elevator-id)
  )
)

;; Schedule inspection
(define-public (schedule-inspection (elevator-id uint) (inspector principal))
  (let
    (
      (inspection-id (+ (var-get inspection-counter) u1))
      (elevator-data (unwrap! (map-get? elevators elevator-id) err-elevator-not-found))
      (inspector-data (unwrap! (map-get? certified-inspectors inspector) err-inspector-not-certified))
    )
    (asserts! (is-eq tx-sender (get building-owner elevator-data)) err-not-authorized)
    (asserts! (get certified inspector-data) err-inspector-not-certified)
    (asserts! (> (get cert-expiry inspector-data) block-height) err-inspector-not-certified)
    
    (map-set inspections inspection-id {
      elevator-id: elevator-id,
      inspector: inspector,
      inspection-date: block-height,
      status: status-scheduled,
      passed: false,
      deficiencies-count: u0,
      notes: "",
      completed-at: u0
    })
    
    (var-set inspection-counter inspection-id)
    (ok inspection-id)
  )
)

;; Complete inspection
(define-public (complete-inspection
    (inspection-id uint)
    (passed bool)
    (deficiencies uint)
    (notes (string-ascii 500)))
  (let
    (
      (inspection-data (unwrap! (map-get? inspections inspection-id) err-inspection-not-found))
      (inspector-data (unwrap! (map-get? certified-inspectors tx-sender) err-not-authorized))
    )
    (asserts! (is-eq tx-sender (get inspector inspection-data)) err-not-authorized)
    (asserts! (get certified inspector-data) err-not-authorized)
    
    (map-set inspections inspection-id (merge inspection-data {
      status: (if passed status-completed status-failed),
      passed: passed,
      deficiencies-count: deficiencies,
      notes: notes,
      completed-at: block-height
    }))
    
    ;; Update elevator record
    (unwrap! (update-elevator-after-inspection 
      (get elevator-id inspection-data) passed inspection-id) err-invalid-input)
    
    (ok true)
  )
)

;; Create repair work order
(define-public (create-repair
    (elevator-id uint)
    (inspection-id uint)
    (deficiency (string-ascii 300))
    (priority uint))
  (let
    (
      (repair-id (+ (var-get repair-counter) u1))
      (elevator-data (unwrap! (map-get? elevators elevator-id) err-elevator-not-found))
      (inspection-data (unwrap! (map-get? inspections inspection-id) err-inspection-not-found))
    )
    (asserts! (or
      (is-eq tx-sender (get building-owner elevator-data))
      (is-eq tx-sender (get inspector inspection-data))
    ) err-not-authorized)
    (asserts! (<= priority priority-critical) err-invalid-input)
    
    (map-set repairs repair-id {
      elevator-id: elevator-id,
      inspection-id: inspection-id,
      deficiency: deficiency,
      priority: priority,
      contractor: none,
      created-at: block-height,
      completed: false,
      completed-at: u0,
      verified: false
    })
    
    (var-set repair-counter repair-id)
    (ok repair-id)
  )
)

;; Assign contractor to repair
(define-public (assign-contractor (repair-id uint) (contractor principal))
  (let
    (
      (repair-data (unwrap! (map-get? repairs repair-id) err-repair-not-found))
      (elevator-data (unwrap! (map-get? elevators (get elevator-id repair-data)) err-elevator-not-found))
      (contractor-data (unwrap! (map-get? contractors contractor) err-not-authorized))
    )
    (asserts! (is-eq tx-sender (get building-owner elevator-data)) err-not-authorized)
    (asserts! (get qualified contractor-data) err-not-authorized)
    
    (map-set repairs repair-id
      (merge repair-data { contractor: (some contractor) }))
    
    (map-set contractors contractor
      (merge contractor-data { active-repairs: (+ (get active-repairs contractor-data) u1) }))
    
    (ok true)
  )
)

;; Complete repair
(define-public (complete-repair (repair-id uint))
  (let
    (
      (repair-data (unwrap! (map-get? repairs repair-id) err-repair-not-found))
      (contractor-assigned (unwrap! (get contractor repair-data) err-not-authorized))
    )
    (asserts! (is-eq tx-sender contractor-assigned) err-not-authorized)
    
    (ok (map-set repairs repair-id
      (merge repair-data {
        completed: true,
        completed-at: block-height
      })))
  )
)

;; Verify repair completion
(define-public (verify-repair (repair-id uint) (inspector principal))
  (let
    (
      (repair-data (unwrap! (map-get? repairs repair-id) err-repair-not-found))
      (inspector-data (unwrap! (map-get? certified-inspectors inspector) err-inspector-not-certified))
    )
    (asserts! (or
      (is-eq tx-sender contract-owner)
      (is-some (map-get? certified-inspectors tx-sender))
    ) err-not-authorized)
    (asserts! (get completed repair-data) err-invalid-input)
    (asserts! (get certified inspector-data) err-inspector-not-certified)
    
    (ok (map-set repairs repair-id
      (merge repair-data { verified: true })))
  )
)

;; Issue operating permit
(define-public (issue-permit
    (elevator-id uint)
    (permit-number (string-ascii 50))
    (inspection-id uint))
  (let
    (
      (permit-id (+ (var-get permit-counter) u1))
      (elevator-data (unwrap! (map-get? elevators elevator-id) err-elevator-not-found))
      (inspection-data (unwrap! (map-get? inspections inspection-id) err-inspection-not-found))
      (expiry-date (+ block-height (var-get inspection-validity-period)))
    )
    (asserts! (is-eq tx-sender contract-owner) err-not-authorized)
    (asserts! (get passed inspection-data) err-invalid-input)
    (asserts! (is-eq (get elevator-id inspection-data) elevator-id) err-invalid-input)
    
    (map-set permits permit-id {
      elevator-id: elevator-id,
      permit-number: permit-number,
      issue-date: block-height,
      expiry-date: expiry-date,
      valid: true,
      inspection-id: inspection-id
    })
    
    (map-set elevators elevator-id
      (merge elevator-data { permit-valid: true }))
    
    (var-set permit-counter permit-id)
    (ok permit-id)
  )
)

;; Read-only functions

(define-read-only (get-elevator (elevator-id uint))
  (ok (map-get? elevators elevator-id))
)

(define-read-only (get-inspection (inspection-id uint))
  (ok (map-get? inspections inspection-id))
)

(define-read-only (get-repair (repair-id uint))
  (ok (map-get? repairs repair-id))
)

(define-read-only (get-permit (permit-id uint))
  (ok (map-get? permits permit-id))
)

(define-read-only (is-inspector-certified (inspector principal))
  (match (map-get? certified-inspectors inspector)
    inspector-data (ok (and (get certified inspector-data) (> (get cert-expiry inspector-data) block-height)))
    (ok false)
  )
)

(define-read-only (is-contractor-qualified (contractor principal))
  (match (map-get? contractors contractor)
    contractor-data (ok (get qualified contractor-data))
    (ok false)
  )
)

(define-read-only (is-building-owner (owner principal))
  (match (map-get? building-owners owner)
    owner-data (ok (get active owner-data))
    (ok false)
  )
)

(define-read-only (get-inspection-validity-period)
  (ok (var-get inspection-validity-period))
)

;; Private functions

(define-private (update-elevator-after-inspection (elevator-id uint) (passed bool) (inspection-id uint))
  (let
    (
      (elevator-data (unwrap! (map-get? elevators elevator-id) err-elevator-not-found))
    )
    (ok (map-set elevators elevator-id (merge elevator-data {
      last-inspection: block-height,
      next-inspection-due: (+ block-height (var-get inspection-validity-period)),
      operational: passed,
      permit-valid: passed
    })))
  )
)


;; title: elevator-inspection-coordinator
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

