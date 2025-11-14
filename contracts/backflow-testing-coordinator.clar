;; Backflow Testing Coordinator Contract
;; Manages backflow preventer testing, certification, and water safety compliance

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-expired-certification (err u105))
(define-constant err-test-not-due (err u106))

;; Data Variables
(define-data-var building-nonce uint u0)
(define-data-var device-nonce uint u0)
(define-data-var tester-nonce uint u0)
(define-data-var test-nonce uint u0)
(define-data-var repair-nonce uint u0)
(define-data-var total-devices uint u0)
(define-data-var total-tests-passed uint u0)
(define-data-var total-tests-failed uint u0)

;; Data Maps

;; Building Registry
(define-map buildings
  { building-id: uint }
  {
    property-address: (string-ascii 100),
    owner-name: (string-ascii 50),
    contact-info: (string-ascii 50),
    building-type: (string-ascii 30),
    registration-date: uint,
    compliance-status: (string-ascii 20),
    registered-by: principal
  }
)

;; Backflow Prevention Devices
(define-map devices
  { device-id: uint }
  {
    building-id: uint,
    device-type: (string-ascii 30),
    serial-number: (string-ascii 50),
    manufacturer: (string-ascii 50),
    installation-date: uint,
    location-description: (string-ascii 100),
    last-test-date: uint,
    next-test-due: uint,
    device-status: (string-ascii 20)
  }
)

;; Certified Testers Registry
(define-map certified-testers
  { tester-id: uint }
  {
    tester-address: principal,
    tester-name: (string-ascii 50),
    certification-number: (string-ascii 30),
    certification-expiry: uint,
    certifying-body: (string-ascii 50),
    tests-completed: uint,
    active-status: bool
  }
)

;; Test Results
(define-map test-results
  { test-id: uint }
  {
    device-id: uint,
    tester-id: uint,
    test-date: uint,
    test-result: (string-ascii 20),
    pressure-reading-1: uint,
    pressure-reading-2: uint,
    valve-condition: (string-ascii 30),
    photo-hash: (optional (buff 32)),
    notes: (string-ascii 200),
    next-test-due: uint,
    submitted-by: principal
  }
)

;; Repair Records
(define-map repair-records
  { repair-id: uint }
  {
    test-id: uint,
    device-id: uint,
    repair-date: uint,
    failure-reason: (string-ascii 100),
    repair-description: (string-ascii 200),
    parts-replaced: (string-ascii 100),
    repair-cost: uint,
    retest-required: bool,
    retest-id: (optional uint),
    repair-status: (string-ascii 20),
    repaired-by: principal
  }
)

;; Compliance Tracking
(define-map compliance-metrics
  { year: uint, month: uint }
  {
    buildings-registered: uint,
    devices-tracked: uint,
    tests-completed: uint,
    tests-passed: uint,
    tests-failed: uint,
    repairs-completed: uint,
    compliance-rate: uint
  }
)

;; Authorization map
(define-map authorized-users
  { user: principal }
  { role: (string-ascii 20), active: bool }
)

;; Tester address to ID mapping
(define-map tester-address-to-id
  { tester-address: principal }
  { tester-id: uint }
)

;; Private Functions

(define-private (is-authorized (caller principal))
  (or 
    (is-eq caller contract-owner)
    (match (map-get? authorized-users { user: caller })
      user-data (get active user-data)
      false
    )
  )
)

(define-private (is-certified-tester (caller principal))
  (match (map-get? tester-address-to-id { tester-address: caller })
    mapping-data
      (match (map-get? certified-testers { tester-id: (get tester-id mapping-data) })
        tester-data (get active-status tester-data)
        false
      )
    false
  )
)

;; Public Functions

;; User Management
(define-public (add-authorized-user (user principal) (role (string-ascii 20)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-users
      { user: user }
      { role: role, active: true }
    ))
  )
)

;; Register Building
(define-public (register-building
  (property-address (string-ascii 100))
  (owner-name (string-ascii 50))
  (contact-info (string-ascii 50))
  (building-type (string-ascii 30))
  (registration-date uint)
)
  (let
    (
      (building-id (+ (var-get building-nonce) u1))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (map-set buildings
      { building-id: building-id }
      {
        property-address: property-address,
        owner-name: owner-name,
        contact-info: contact-info,
        building-type: building-type,
        registration-date: registration-date,
        compliance-status: "pending",
        registered-by: tx-sender
      }
    )
    (var-set building-nonce building-id)
    (ok building-id)
  )
)

;; Register Backflow Device
(define-public (register-device
  (building-id uint)
  (device-type (string-ascii 30))
  (serial-number (string-ascii 50))
  (manufacturer (string-ascii 50))
  (installation-date uint)
  (location-description (string-ascii 100))
  (next-test-due uint)
)
  (let
    (
      (device-id (+ (var-get device-nonce) u1))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (is-some (map-get? buildings { building-id: building-id })) err-not-found)
    (map-set devices
      { device-id: device-id }
      {
        building-id: building-id,
        device-type: device-type,
        serial-number: serial-number,
        manufacturer: manufacturer,
        installation-date: installation-date,
        location-description: location-description,
        last-test-date: u0,
        next-test-due: next-test-due,
        device-status: "active"
      }
    )
    (var-set device-nonce device-id)
    (var-set total-devices (+ (var-get total-devices) u1))
    (ok device-id)
  )
)

;; Register Certified Tester
(define-public (register-tester
  (tester-address principal)
  (tester-name (string-ascii 50))
  (certification-number (string-ascii 30))
  (certification-expiry uint)
  (certifying-body (string-ascii 50))
)
  (let
    (
      (tester-id (+ (var-get tester-nonce) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set certified-testers
      { tester-id: tester-id }
      {
        tester-address: tester-address,
        tester-name: tester-name,
        certification-number: certification-number,
        certification-expiry: certification-expiry,
        certifying-body: certifying-body,
        tests-completed: u0,
        active-status: true
      }
    )
    (map-set tester-address-to-id
      { tester-address: tester-address }
      { tester-id: tester-id }
    )
    (var-set tester-nonce tester-id)
    (ok tester-id)
  )
)

;; Submit Test Results
(define-public (submit-test-result
  (device-id uint)
  (test-date uint)
  (test-result (string-ascii 20))
  (pressure-reading-1 uint)
  (pressure-reading-2 uint)
  (valve-condition (string-ascii 30))
  (photo-hash (optional (buff 32)))
  (notes (string-ascii 200))
  (next-test-due uint)
)
  (let
    (
      (test-id (+ (var-get test-nonce) u1))
      (device (unwrap! (map-get? devices { device-id: device-id }) err-not-found))
      (tester-mapping (unwrap! (map-get? tester-address-to-id { tester-address: tx-sender }) err-unauthorized))
      (tester (unwrap! (map-get? certified-testers { tester-id: (get tester-id tester-mapping) }) err-unauthorized))
    )
    (asserts! (is-certified-tester tx-sender) err-unauthorized)
    (asserts! (< test-date (get certification-expiry tester)) err-expired-certification)
    (map-set test-results
      { test-id: test-id }
      {
        device-id: device-id,
        tester-id: (get tester-id tester-mapping),
        test-date: test-date,
        test-result: test-result,
        pressure-reading-1: pressure-reading-1,
        pressure-reading-2: pressure-reading-2,
        valve-condition: valve-condition,
        photo-hash: photo-hash,
        notes: notes,
        next-test-due: next-test-due,
        submitted-by: tx-sender
      }
    )
    (map-set devices
      { device-id: device-id }
      (merge device {
        last-test-date: test-date,
        next-test-due: next-test-due,
        device-status: test-result
      })
    )
    (map-set certified-testers
      { tester-id: (get tester-id tester-mapping) }
      (merge tester {
        tests-completed: (+ (get tests-completed tester) u1)
      })
    )
    (if (is-eq test-result "passed")
      (var-set total-tests-passed (+ (var-get total-tests-passed) u1))
      (var-set total-tests-failed (+ (var-get total-tests-failed) u1))
    )
    (var-set test-nonce test-id)
    (ok test-id)
  )
)

;; Document Repair
(define-public (document-repair
  (test-id uint)
  (device-id uint)
  (repair-date uint)
  (failure-reason (string-ascii 100))
  (repair-description (string-ascii 200))
  (parts-replaced (string-ascii 100))
  (repair-cost uint)
  (retest-required bool)
)
  (let
    (
      (repair-id (+ (var-get repair-nonce) u1))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (is-some (map-get? test-results { test-id: test-id })) err-not-found)
    (asserts! (is-some (map-get? devices { device-id: device-id })) err-not-found)
    (map-set repair-records
      { repair-id: repair-id }
      {
        test-id: test-id,
        device-id: device-id,
        repair-date: repair-date,
        failure-reason: failure-reason,
        repair-description: repair-description,
        parts-replaced: parts-replaced,
        repair-cost: repair-cost,
        retest-required: retest-required,
        retest-id: none,
        repair-status: "completed",
        repaired-by: tx-sender
      }
    )
    (var-set repair-nonce repair-id)
    (ok repair-id)
  )
)

;; Link Retest to Repair
(define-public (link-retest-to-repair (repair-id uint) (retest-id uint))
  (let
    (
      (repair (unwrap! (map-get? repair-records { repair-id: repair-id }) err-not-found))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (is-some (map-get? test-results { test-id: retest-id })) err-not-found)
    (ok (map-set repair-records
      { repair-id: repair-id }
      (merge repair { retest-id: (some retest-id) })
    ))
  )
)

;; Update Building Compliance Status
(define-public (update-building-compliance (building-id uint) (new-status (string-ascii 20)))
  (let
    (
      (building (unwrap! (map-get? buildings { building-id: building-id }) err-not-found))
    )
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (ok (map-set buildings
      { building-id: building-id }
      (merge building { compliance-status: new-status })
    ))
  )
)

;; Update Compliance Metrics
(define-public (update-compliance-metrics
  (year uint)
  (month uint)
  (buildings-registered uint)
  (devices-tracked uint)
  (tests-completed uint)
  (tests-passed uint)
  (tests-failed uint)
  (repairs-completed uint)
  (compliance-rate uint)
)
  (begin
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (ok (map-set compliance-metrics
      { year: year, month: month }
      {
        buildings-registered: buildings-registered,
        devices-tracked: devices-tracked,
        tests-completed: tests-completed,
        tests-passed: tests-passed,
        tests-failed: tests-failed,
        repairs-completed: repairs-completed,
        compliance-rate: compliance-rate
      }
    ))
  )
)

;; Deactivate Tester
(define-public (deactivate-tester (tester-id uint))
  (let
    (
      (tester (unwrap! (map-get? certified-testers { tester-id: tester-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set certified-testers
      { tester-id: tester-id }
      (merge tester { active-status: false })
    ))
  )
)

;; Read-only Functions

(define-read-only (get-building (building-id uint))
  (map-get? buildings { building-id: building-id })
)

(define-read-only (get-device (device-id uint))
  (map-get? devices { device-id: device-id })
)

(define-read-only (get-tester (tester-id uint))
  (map-get? certified-testers { tester-id: tester-id })
)

(define-read-only (get-test-result (test-id uint))
  (map-get? test-results { test-id: test-id })
)

(define-read-only (get-repair-record (repair-id uint))
  (map-get? repair-records { repair-id: repair-id })
)

(define-read-only (get-compliance-metrics (year uint) (month uint))
  (map-get? compliance-metrics { year: year, month: month })
)

(define-read-only (get-user-authorization (user principal))
  (map-get? authorized-users { user: user })
)

(define-read-only (get-total-devices)
  (var-get total-devices)
)

(define-read-only (get-total-tests-passed)
  (var-get total-tests-passed)
)

(define-read-only (get-total-tests-failed)
  (var-get total-tests-failed)
)

(define-read-only (get-building-count)
  (var-get building-nonce)
)

(define-read-only (get-device-count)
  (var-get device-nonce)
)

(define-read-only (get-test-count)
  (var-get test-nonce)
)

(define-read-only (calculate-pass-rate)
  (let
    (
      (passed (var-get total-tests-passed))
      (failed (var-get total-tests-failed))
      (total (+ passed failed))
    )
    (if (> total u0)
      (ok (/ (* passed u10000) total))
      (ok u0)
    )
  )
)


;; title: backflow-testing-coordinator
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

