;; DeviceNet Medical Device Registry
;; A comprehensive system for tracking medical implants, devices, and recalls
;; Ensures patient safety through transparent device lifecycle management

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_DEVICE_NOT_FOUND (err u101))
(define-constant ERR_DEVICE_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_STATUS (err u103))
(define-constant ERR_PATIENT_NOT_FOUND (err u104))
(define-constant ERR_RECALL_NOT_FOUND (err u105))
(define-constant ERR_DEVICE_ALREADY_RECALLED (err u106))
(define-constant ERR_INVALID_DEVICE_TYPE (err u107))
(define-constant ERR_INVALID_RISK_LEVEL (err u108))
(define-constant ERR_MANUFACTURER_NOT_FOUND (err u109))
(define-constant ERR_HOSPITAL_NOT_FOUND (err u110))

;; Device Status Constants
(define-constant STATUS_ACTIVE u1)
(define-constant STATUS_RECALLED u2)
(define-constant STATUS_EXPIRED u3)
(define-constant STATUS_REMOVED u4)

;; Risk Level Constants
(define-constant RISK_LOW u1)
(define-constant RISK_MEDIUM u2)
(define-constant RISK_HIGH u3)
(define-constant RISK_CRITICAL u4)

;; Device Type Constants
(define-constant TYPE_PACEMAKER u1)
(define-constant TYPE_HIP_IMPLANT u2)
(define-constant TYPE_KNEE_IMPLANT u3)
(define-constant TYPE_HEART_VALVE u4)
(define-constant TYPE_STENT u5)
(define-constant TYPE_COCHLEAR_IMPLANT u6)
(define-constant TYPE_INSULIN_PUMP u7)
(define-constant TYPE_NEUROSTIMULATOR u8)
(define-constant TYPE_OTHER u9)

;; Data Variables
(define-data-var next-device-id uint u1)
(define-data-var next-patient-id uint u1)
(define-data-var next-recall-id uint u1)
(define-data-var next-manufacturer-id uint u1)
(define-data-var next-hospital-id uint u1)
(define-data-var total-devices uint u0)
(define-data-var total-active-devices uint u0)
(define-data-var total-recalled-devices uint u0)

;; Data Maps

;; Device Information
(define-map devices
    { device-id: uint }
    {
        serial-number: (string-ascii 50),
        device-type: uint,
        manufacturer-id: uint,
        model-name: (string-ascii 100),
        manufacturing-date: uint,
        expiry-date: uint,
        lot-number: (string-ascii 30),
        status: uint,
        risk-level: uint,
        fda-approval-number: (string-ascii 20),
        implant-date: uint,
        patient-id: uint,
        hospital-id: uint,
        surgeon-principal: principal,
        notes: (string-ascii 500)
    }
)

;; Patient Information
(define-map patients
    { patient-id: uint }
    {
        patient-identifier: (string-ascii 50),
        date-of-birth: uint,
        hospital-id: uint,
        emergency-contact: (string-ascii 100),
        medical-record-hash: (buff 32),
        consent-given: bool,
        registration-date: uint
    }
)

;; Manufacturer Information
(define-map manufacturers
    { manufacturer-id: uint }
    {
        name: (string-ascii 100),
        license-number: (string-ascii 30),
        contact-info: (string-ascii 200),
        certification-level: uint,
        registration-date: uint,
        active-status: bool
    }
)

;; Hospital Information
(define-map hospitals
    { hospital-id: uint }
    {
        name: (string-ascii 100),
        license-number: (string-ascii 30),
        address: (string-ascii 200),
        contact-info: (string-ascii 150),
        accreditation-level: uint,
        registration-date: uint,
        authorized-principals: (list 10 principal)
    }
)

;; Recall Information
(define-map recalls
    { recall-id: uint }
    {
        device-type: uint,
        manufacturer-id: uint,
        lot-numbers: (list 20 (string-ascii 30)),
        recall-reason: (string-ascii 500),
        severity-level: uint,
        recall-date: uint,
        affected-device-count: uint,
        fda-recall-number: (string-ascii 30),
        corrective-action: (string-ascii 300),
        recall-status: uint
    }
)

;; Device-Patient History
(define-map device-patient-history
    { device-id: uint, sequence: uint }
    {
        patient-id: uint,
        implant-date: uint,
        removal-date: (optional uint),
        surgeon-principal: principal,
        hospital-id: uint,
        procedure-notes: (string-ascii 300)
    }
)

;; Authorization Maps
(define-map authorized-manufacturers { principal: principal } { manufacturer-id: uint })
(define-map authorized-hospitals { principal: principal } { hospital-id: uint })
(define-map authorized-surgeons { principal: principal } { hospital-id: uint, license-number: (string-ascii 30) })

;; Public Functions

;; Register a new manufacturer
(define-public (register-manufacturer (name (string-ascii 100)) 
                                     (license-number (string-ascii 30))
                                     (contact-info (string-ascii 200))
                                     (certification-level uint))
    (let ((manufacturer-id (var-get next-manufacturer-id)))
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-set manufacturers
            { manufacturer-id: manufacturer-id }
            {
                name: name,
                license-number: license-number,
                contact-info: contact-info,
                certification-level: certification-level,
                registration-date: stacks-block-height,
                active-status: true
            }
        )
        (var-set next-manufacturer-id (+ manufacturer-id u1))
        (ok manufacturer-id)
    )
)

;; Register a new hospital
(define-public (register-hospital (name (string-ascii 100))
                                 (license-number (string-ascii 30))
                                 (address (string-ascii 200))
                                 (contact-info (string-ascii 150))
                                 (accreditation-level uint)
                                 (authorized-principals (list 10 principal)))
    (let ((hospital-id (var-get next-hospital-id)))
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (map-set hospitals
            { hospital-id: hospital-id }
            {
                name: name,
                license-number: license-number,
                address: address,
                contact-info: contact-info,
                accreditation-level: accreditation-level,
                registration-date: stacks-block-height,
                authorized-principals: authorized-principals
            }
        )
        (var-set next-hospital-id (+ hospital-id u1))
        (ok hospital-id)
    )
)

;; Register a new patient
(define-public (register-patient (patient-identifier (string-ascii 50))
                                (date-of-birth uint)
                                (hospital-id uint)
                                (emergency-contact (string-ascii 100))
                                (medical-record-hash (buff 32))
                                (consent-given bool))
    (let ((patient-id (var-get next-patient-id)))
        (asserts! (is-hospital-authorized tx-sender hospital-id) ERR_UNAUTHORIZED)
        (asserts! (is-some (map-get? hospitals { hospital-id: hospital-id })) ERR_HOSPITAL_NOT_FOUND)
        (map-set patients
            { patient-id: patient-id }
            {
                patient-identifier: patient-identifier,
                date-of-birth: date-of-birth,
                hospital-id: hospital-id,
                emergency-contact: emergency-contact,
                medical-record-hash: medical-record-hash,
                consent-given: consent-given,
                registration-date: stacks-block-height
            }
        )
        (var-set next-patient-id (+ patient-id u1))
        (ok patient-id)
    )
)

;; Register a new medical device
(define-public (register-device (serial-number (string-ascii 50))
                               (device-type uint)
                               (manufacturer-id uint)
                               (model-name (string-ascii 100))
                               (manufacturing-date uint)
                               (expiry-date uint)
                               (lot-number (string-ascii 30))
                               (risk-level uint)
                               (fda-approval-number (string-ascii 20)))
    (let ((device-id (var-get next-device-id)))
        (asserts! (is-manufacturer-authorized tx-sender manufacturer-id) ERR_UNAUTHORIZED)
        (asserts! (is-valid-device-type device-type) ERR_INVALID_DEVICE_TYPE)
        (asserts! (is-valid-risk-level risk-level) ERR_INVALID_RISK_LEVEL)
        (asserts! (is-some (map-get? manufacturers { manufacturer-id: manufacturer-id })) ERR_MANUFACTURER_NOT_FOUND)
        
        (map-set devices
            { device-id: device-id }
            {
                serial-number: serial-number,
                device-type: device-type,
                manufacturer-id: manufacturer-id,
                model-name: model-name,
                manufacturing-date: manufacturing-date,
                expiry-date: expiry-date,
                lot-number: lot-number,
                status: STATUS_ACTIVE,
                risk-level: risk-level,
                fda-approval-number: fda-approval-number,
                implant-date: u0,
                patient-id: u0,
                hospital-id: u0,
                surgeon-principal: tx-sender,
                notes: ""
            }
        )
        
        (var-set next-device-id (+ device-id u1))
        (var-set total-devices (+ (var-get total-devices) u1))
        (var-set total-active-devices (+ (var-get total-active-devices) u1))
        (ok device-id)
    )
)

;; Implant a device in a patient
(define-public (implant-device (device-id uint)
                              (patient-id uint)
                              (hospital-id uint)
                              (procedure-notes (string-ascii 300)))
    (let ((device (unwrap! (map-get? devices { device-id: device-id }) ERR_DEVICE_NOT_FOUND))
          (patient (unwrap! (map-get? patients { patient-id: patient-id }) ERR_PATIENT_NOT_FOUND)))
        
        (asserts! (is-hospital-authorized tx-sender hospital-id) ERR_UNAUTHORIZED)
        (asserts! (is-eq (get status device) STATUS_ACTIVE) ERR_INVALID_STATUS)
        (asserts! (is-eq (get implant-date device) u0) ERR_DEVICE_ALREADY_EXISTS)
        
        (map-set devices
            { device-id: device-id }
            (merge device {
                implant-date: stacks-block-height,
                patient-id: patient-id,
                hospital-id: hospital-id,
                surgeon-principal: tx-sender,
                notes: procedure-notes
            })
        )
        
        ;; Record in device-patient history
        (map-set device-patient-history
            { device-id: device-id, sequence: u1 }
            {
                patient-id: patient-id,
                implant-date: stacks-block-height,
                removal-date: none,
                surgeon-principal: tx-sender,
                hospital-id: hospital-id,
                procedure-notes: procedure-notes
            }
        )
        
        (ok true)
    )
)

;; Issue a device recall
(define-public (issue-recall (device-type uint)
                            (manufacturer-id uint)
                            (lot-numbers (list 20 (string-ascii 30)))
                            (recall-reason (string-ascii 500))
                            (severity-level uint)
                            (fda-recall-number (string-ascii 30))
                            (corrective-action (string-ascii 300)))
    (let ((recall-id (var-get next-recall-id)))
        (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
        (asserts! (is-valid-device-type device-type) ERR_INVALID_DEVICE_TYPE)
        (asserts! (is-some (map-get? manufacturers { manufacturer-id: manufacturer-id })) ERR_MANUFACTURER_NOT_FOUND)
        
        (map-set recalls
            { recall-id: recall-id }
            {
                device-type: device-type,
                manufacturer-id: manufacturer-id,
                lot-numbers: lot-numbers,
                recall-reason: recall-reason,
                severity-level: severity-level,
                recall-date: stacks-block-height,
                affected-device-count: u0,
                fda-recall-number: fda-recall-number,
                corrective-action: corrective-action,
                recall-status: STATUS_ACTIVE
            }
        )
        
        (var-set next-recall-id (+ recall-id u1))
        (ok recall-id)
    )
)

;; Update device status (for recalls, removals, etc.)
(define-public (update-device-status (device-id uint) (new-status uint) (notes (string-ascii 500)))
    (let ((device (unwrap! (map-get? devices { device-id: device-id }) ERR_DEVICE_NOT_FOUND)))
        (asserts! (or (is-hospital-authorized tx-sender (get hospital-id device))
                     (is-eq tx-sender CONTRACT_OWNER)) ERR_UNAUTHORIZED)
        (asserts! (is-valid-status new-status) ERR_INVALID_STATUS)
        
        ;; Update counters based on status change
        (if (and (is-eq (get status device) STATUS_ACTIVE) (not (is-eq new-status STATUS_ACTIVE)))
            (var-set total-active-devices (- (var-get total-active-devices) u1))
            true
        )
        
        (if (and (not (is-eq (get status device) STATUS_ACTIVE)) (is-eq new-status STATUS_ACTIVE))
            (var-set total-active-devices (+ (var-get total-active-devices) u1))
            true
        )
        
        (if (is-eq new-status STATUS_RECALLED)
            (var-set total-recalled-devices (+ (var-get total-recalled-devices) u1))
            true
        )
        
        (map-set devices
            { device-id: device-id }
            (merge device {
                status: new-status,
                notes: notes
            })
        )
        
        (ok true)
    )
)

;; Read-Only Functions

;; Get device information
(define-read-only (get-device (device-id uint))
    (map-get? devices { device-id: device-id })
)

;; Get patient information
(define-read-only (get-patient (patient-id uint))
    (map-get? patients { patient-id: patient-id })
)

;; Get manufacturer information
(define-read-only (get-manufacturer (manufacturer-id uint))
    (map-get? manufacturers { manufacturer-id: manufacturer-id })
)

;; Get hospital information
(define-read-only (get-hospital (hospital-id uint))
    (map-get? hospitals { hospital-id: hospital-id })
)

;; Get recall information
(define-read-only (get-recall (recall-id uint))
    (map-get? recalls { recall-id: recall-id })
)

;; Get total statistics
(define-read-only (get-statistics)
    {
        total-devices: (var-get total-devices),
        total-active-devices: (var-get total-active-devices),
        total-recalled-devices: (var-get total-recalled-devices),
        total-patients: (- (var-get next-patient-id) u1),
        total-manufacturers: (- (var-get next-manufacturer-id) u1),
        total-hospitals: (- (var-get next-hospital-id) u1),
        total-recalls: (- (var-get next-recall-id) u1)
    }
)

;; Check if device is affected by any recall
(define-read-only (is-device-recalled (device-id uint))
    (let ((device (map-get? devices { device-id: device-id })))
        (match device
            device-data (is-eq (get status device-data) STATUS_RECALLED)
            false
        )
    )
)

;; Get device history for a patient
(define-read-only (get-patient-device-history (patient-id uint))
    ;; This would require iteration in a real implementation
    ;; For now, returns basic patient info
    (map-get? patients { patient-id: patient-id })
)

;; Private Functions

;; Validate device type
(define-private (is-valid-device-type (device-type uint))
    (and (>= device-type TYPE_PACEMAKER) (<= device-type TYPE_OTHER))
)

;; Validate risk level
(define-private (is-valid-risk-level (risk-level uint))
    (and (>= risk-level RISK_LOW) (<= risk-level RISK_CRITICAL))
)

;; Validate status
(define-private (is-valid-status (status uint))
    (and (>= status STATUS_ACTIVE) (<= status STATUS_REMOVED))
)

;; Check if principal is authorized for manufacturer
(define-private (is-manufacturer-authorized (principal principal) (manufacturer-id uint))
    (match (map-get? authorized-manufacturers { principal: principal })
        auth-info (is-eq (get manufacturer-id auth-info) manufacturer-id)
        (is-eq principal CONTRACT_OWNER)
    )
)

;; Check if principal is authorized for hospital
(define-private (is-hospital-authorized (principal principal) (hospital-id uint))
    (match (map-get? hospitals { hospital-id: hospital-id })
        hospital-info 
            (or (is-some (index-of (get authorized-principals hospital-info) principal))
                (is-eq principal CONTRACT_OWNER))
        false
    )
)

