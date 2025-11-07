;; title: title-registrar
;; version: 1.0.0
;; summary: Property title registration and management system
;; description: Records property titles, tracks ownership transfers, verifies liens,
;;              maintains chain of title, and enables title searches

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROPERTY-EXISTS (err u101))
(define-constant ERR-PROPERTY-NOT-FOUND (err u102))
(define-constant ERR-NOT-OWNER (err u103))
(define-constant ERR-INVALID-TRANSFER (err u104))
(define-constant ERR-LIEN-EXISTS (err u105))
(define-constant ERR-LIEN-NOT-FOUND (err u106))
(define-constant ERR-INVALID-AMOUNT (err u107))
(define-constant ERR-INVALID-PARAMETERS (err u108))

;; Data variables
(define-data-var contract-owner principal tx-sender)
(define-data-var property-counter uint u0)
(define-data-var transfer-counter uint u0)
(define-data-var lien-counter uint u0)

;; Property title structure
(define-map properties
  { property-id: uint }
  {
    owner: principal,
    legal-description: (string-ascii 500),
    property-address: (string-ascii 200),
    lot-number: (string-ascii 50),
    parcel-number: (string-ascii 50),
    registered-at: uint,
    last-transfer: uint,
    is-active: bool
  }
)

;; Transfer history tracking
(define-map transfer-history
  { transfer-id: uint }
  {
    property-id: uint,
    from-owner: principal,
    to-owner: principal,
    transfer-date: uint,
    transfer-price: uint,
    transfer-type: (string-ascii 50),
    notes: (string-ascii 300)
  }
)

;; Property transfer index for chain of title
(define-map property-transfers
  { property-id: uint, transfer-index: uint }
  { transfer-id: uint }
)

;; Transfer count per property
(define-map property-transfer-count
  { property-id: uint }
  { count: uint }
)

;; Lien records
(define-map liens
  { lien-id: uint }
  {
    property-id: uint,
    lien-holder: principal,
    lien-amount: uint,
    lien-type: (string-ascii 50),
    recorded-at: uint,
    is-released: bool,
    priority: uint
  }
)

;; Property lien index
(define-map property-liens
  { property-id: uint, lien-index: uint }
  { lien-id: uint }
)

;; Lien count per property
(define-map property-lien-count
  { property-id: uint }
  { count: uint }
)

;; Register new property title
(define-public (register-property
  (legal-description (string-ascii 500))
  (property-address (string-ascii 200))
  (lot-number (string-ascii 50))
  (parcel-number (string-ascii 50)))
  (let
    (
      (property-id (+ (var-get property-counter) u1))
      (caller tx-sender)
    )
    ;; Validate inputs
    (asserts! (> (len legal-description) u0) ERR-INVALID-PARAMETERS)
    (asserts! (> (len property-address) u0) ERR-INVALID-PARAMETERS)
    
    ;; Create property record
    (map-set properties
      { property-id: property-id }
      {
        owner: caller,
        legal-description: legal-description,
        property-address: property-address,
        lot-number: lot-number,
        parcel-number: parcel-number,
        registered-at: stacks-block-height,
        last-transfer: stacks-block-height,
        is-active: true
      }
    )
    
    ;; Initialize transfer count
    (map-set property-transfer-count
      { property-id: property-id }
      { count: u0 }
    )
    
    ;; Initialize lien count
    (map-set property-lien-count
      { property-id: property-id }
      { count: u0 }
    )
    
    ;; Update counter
    (var-set property-counter property-id)
    
    (ok property-id)
  )
)

;; Transfer property ownership
(define-public (transfer-ownership
  (property-id uint)
  (new-owner principal)
  (transfer-price uint)
  (transfer-type (string-ascii 50))
  (notes (string-ascii 300)))
  (let
    (
      (property (unwrap! (map-get? properties { property-id: property-id }) ERR-PROPERTY-NOT-FOUND))
      (current-owner (get owner property))
      (transfer-id (+ (var-get transfer-counter) u1))
      (transfer-count (default-to { count: u0 } (map-get? property-transfer-count { property-id: property-id })))
      (new-count (+ (get count transfer-count) u1))
    )
    ;; Verify caller is current owner
    (asserts! (is-eq tx-sender current-owner) ERR-NOT-OWNER)
    
    ;; Validate new owner
    (asserts! (not (is-eq new-owner current-owner)) ERR-INVALID-TRANSFER)
    
    ;; Record transfer in history
    (map-set transfer-history
      { transfer-id: transfer-id }
      {
        property-id: property-id,
        from-owner: current-owner,
        to-owner: new-owner,
        transfer-date: stacks-block-height,
        transfer-price: transfer-price,
        transfer-type: transfer-type,
        notes: notes
      }
    )
    
    ;; Add to property transfer index
    (map-set property-transfers
      { property-id: property-id, transfer-index: new-count }
      { transfer-id: transfer-id }
    )
    
    ;; Update transfer count
    (map-set property-transfer-count
      { property-id: property-id }
      { count: new-count }
    )
    
    ;; Update property ownership
    (map-set properties
      { property-id: property-id }
      (merge property {
        owner: new-owner,
        last-transfer: stacks-block-height
      })
    )
    
    ;; Update counter
    (var-set transfer-counter transfer-id)
    
    (ok transfer-id)
  )
)

;; Record a lien against property
(define-public (record-lien
  (property-id uint)
  (lien-amount uint)
  (lien-type (string-ascii 50)))
  (let
    (
      (property (unwrap! (map-get? properties { property-id: property-id }) ERR-PROPERTY-NOT-FOUND))
      (lien-id (+ (var-get lien-counter) u1))
      (lien-count (default-to { count: u0 } (map-get? property-lien-count { property-id: property-id })))
      (new-count (+ (get count lien-count) u1))
    )
    ;; Validate amount
    (asserts! (> lien-amount u0) ERR-INVALID-AMOUNT)
    
    ;; Create lien record
    (map-set liens
      { lien-id: lien-id }
      {
        property-id: property-id,
        lien-holder: tx-sender,
        lien-amount: lien-amount,
        lien-type: lien-type,
        recorded-at: stacks-block-height,
        is-released: false,
        priority: new-count
      }
    )
    
    ;; Add to property lien index
    (map-set property-liens
      { property-id: property-id, lien-index: new-count }
      { lien-id: lien-id }
    )
    
    ;; Update lien count
    (map-set property-lien-count
      { property-id: property-id }
      { count: new-count }
    )
    
    ;; Update counter
    (var-set lien-counter lien-id)
    
    (ok lien-id)
  )
)

;; Release a lien
(define-public (release-lien (lien-id uint))
  (let
    (
      (lien (unwrap! (map-get? liens { lien-id: lien-id }) ERR-LIEN-NOT-FOUND))
    )
    ;; Verify caller is lien holder
    (asserts! (is-eq tx-sender (get lien-holder lien)) ERR-NOT-AUTHORIZED)
    
    ;; Verify lien not already released
    (asserts! (not (get is-released lien)) ERR-INVALID-PARAMETERS)
    
    ;; Update lien status
    (map-set liens
      { lien-id: lien-id }
      (merge lien { is-released: true })
    )
    
    (ok true)
  )
)

;; Read-only functions

;; Get property details
(define-read-only (get-property (property-id uint))
  (map-get? properties { property-id: property-id })
)

;; Get property owner
(define-read-only (get-property-owner (property-id uint))
  (match (map-get? properties { property-id: property-id })
    property (ok (get owner property))
    ERR-PROPERTY-NOT-FOUND
  )
)

;; Get transfer details
(define-read-only (get-transfer (transfer-id uint))
  (map-get? transfer-history { transfer-id: transfer-id })
)

;; Get transfer by property and index
(define-read-only (get-property-transfer (property-id uint) (transfer-index uint))
  (match (map-get? property-transfers { property-id: property-id, transfer-index: transfer-index })
    transfer-ref (map-get? transfer-history { transfer-id: (get transfer-id transfer-ref) })
    none
  )
)

;; Get transfer count for property
(define-read-only (get-transfer-count (property-id uint))
  (default-to { count: u0 } (map-get? property-transfer-count { property-id: property-id }))
)

;; Get lien details
(define-read-only (get-lien (lien-id uint))
  (map-get? liens { lien-id: lien-id })
)

;; Get lien by property and index
(define-read-only (get-property-lien (property-id uint) (lien-index uint))
  (match (map-get? property-liens { property-id: property-id, lien-index: lien-index })
    lien-ref (map-get? liens { lien-id: (get lien-id lien-ref) })
    none
  )
)

;; Get lien count for property
(define-read-only (get-lien-count (property-id uint))
  (default-to { count: u0 } (map-get? property-lien-count { property-id: property-id }))
)

;; Verify if address is property owner
(define-read-only (is-property-owner (property-id uint) (address principal))
  (match (map-get? properties { property-id: property-id })
    property (ok (is-eq address (get owner property)))
    ERR-PROPERTY-NOT-FOUND
  )
)

;; Get total registered properties
(define-read-only (get-property-count)
  (ok (var-get property-counter))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok (var-get contract-owner))
)

