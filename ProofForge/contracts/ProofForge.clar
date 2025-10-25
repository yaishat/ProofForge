;; ProofForge - Decentralized Academic Credential Minting on Stacks
;; A smart contract for immutable academic achievement verification

;; Constants
(define-constant FORGE_ADMIN tx-sender)
(define-constant ERR_FORBIDDEN (err u300))
(define-constant ERR_CREDENTIAL_MINTED (err u301))
(define-constant ERR_CREDENTIAL_MISSING (err u302))
(define-constant ERR_INVALID_PROOF (err u303))
(define-constant ERR_RATE_ERROR (err u304))
(define-constant ERR_TRANSACTION_FAILED (err u305))

;; Data Variables
(define-data-var minting-rate uint u2000000) ;; 2 STX in microSTX
(define-data-var total-credentials uint u0)
(define-data-var forge-active bool true)

;; Data Maps
(define-map minted-credentials 
  { proof-id: (buff 32) }
  {
    issuer: principal,
    minted-timestamp: uint,
    blockchain-height: uint,
    credential-title: (string-ascii 256),
    rate-applied: uint
  }
)

(define-map issuer-credential-ledger
  { issuer: principal }
  { issued: uint }
)

(define-map credential-authority
  { proof-id: (buff 32) }
  { authority: principal }
)

;; Public Functions

;; Mint a new credential with proof ID and title
(define-public (mint-credential (proof-id (buff 32)) (credential-title (string-ascii 256)))
  (let
    (
      (current-rate (var-get minting-rate))
      (current-height block-height)
      (current-timestamp (unwrap! (get-block-info? time current-height) ERR_INVALID_PROOF))
    )
    (asserts! (var-get forge-active) ERR_FORBIDDEN)
    (asserts! (> (len proof-id) u0) ERR_INVALID_PROOF)
    (asserts! (is-none (map-get? minted-credentials { proof-id: proof-id })) ERR_CREDENTIAL_MINTED)
    
    ;; Process minting payment
    (try! (stx-transfer? current-rate tx-sender (as-contract tx-sender)))
    
    ;; Register credential
    (map-set minted-credentials
      { proof-id: proof-id }
      {
        issuer: tx-sender,
        minted-timestamp: current-timestamp,
        blockchain-height: current-height,
        credential-title: credential-title,
        rate-applied: current-rate
      }
    )
    
    ;; Establish authority
    (map-set credential-authority
      { proof-id: proof-id }
      { authority: tx-sender }
    )
    
    ;; Update issuer ledger
    (map-set issuer-credential-ledger
      { issuer: tx-sender }
      { issued: (+ (get-issuer-total tx-sender) u1) }
    )
    
    ;; Increment global tally
    (var-set total-credentials (+ (var-get total-credentials) u1))
    
    (ok { 
      proof-id: proof-id,
      issuer: tx-sender,
      minted-timestamp: current-timestamp,
      blockchain-height: current-height
    })
  )
)

;; Validate a credential
(define-public (validate-credential (proof-id (buff 32)))
  (match (map-get? minted-credentials { proof-id: proof-id })
    credential-data (ok credential-data)
    ERR_CREDENTIAL_MISSING
  )
)

;; Update credential title
(define-public (update-title (proof-id (buff 32)) (new-title (string-ascii 256)))
  (let
    (
      (existing-credential (unwrap! (map-get? minted-credentials { proof-id: proof-id }) ERR_CREDENTIAL_MISSING))
      (authority-record (unwrap! (map-get? credential-authority { proof-id: proof-id }) ERR_CREDENTIAL_MISSING))
    )
    (asserts! (is-eq tx-sender (get authority authority-record)) ERR_FORBIDDEN)
    
    (map-set minted-credentials
      { proof-id: proof-id }
      (merge existing-credential { credential-title: new-title })
    )
    
    (ok true)
  )
)

;; Batch mint credentials
(define-public (batch-mint (proof-ids (list 10 (buff 32))) (titles (list 10 (string-ascii 256))))
  (let
    (
      (total-rate (* (var-get minting-rate) (len proof-ids)))
    )
    (asserts! (var-get forge-active) ERR_FORBIDDEN)
    (asserts! (is-eq (len proof-ids) (len titles)) ERR_INVALID_PROOF)
    
    ;; Process batch payment
    (try! (stx-transfer? total-rate tx-sender (as-contract tx-sender)))
    
    ;; Execute batch minting
    (ok (map forge-single-credential proof-ids titles))
  )
)

;; Admin Functions

;; Set minting rate (forge admin only)
(define-public (set-minting-rate (new-rate uint))
  (begin
    (asserts! (is-eq tx-sender FORGE_ADMIN) ERR_FORBIDDEN)
    (asserts! (> new-rate u0) ERR_RATE_ERROR)
    (var-set minting-rate new-rate)
    (ok new-rate)
  )
)

;; Toggle forge status
(define-public (toggle-forge (active bool))
  (begin
    (asserts! (is-eq tx-sender FORGE_ADMIN) ERR_FORBIDDEN)
    (var-set forge-active active)
    (ok active)
  )
)

;; Withdraw forge earnings (forge admin only)
(define-public (withdraw-earnings (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender FORGE_ADMIN) ERR_FORBIDDEN)
    (try! (as-contract (stx-transfer? amount tx-sender recipient)))
    (ok amount)
  )
)

;; Read-only Functions

;; Get credential information
(define-read-only (get-credential-info (proof-id (buff 32)))
  (map-get? minted-credentials { proof-id: proof-id })
)

;; Get credential authority
(define-read-only (get-credential-authority (proof-id (buff 32)))
  (map-get? credential-authority { proof-id: proof-id })
)

;; Check if credential exists
(define-read-only (is-credential-minted (proof-id (buff 32)))
  (is-some (map-get? minted-credentials { proof-id: proof-id }))
)

;; Get issuer's total credentials
(define-read-only (get-issuer-total (issuer principal))
  (default-to u0 (get issued (map-get? issuer-credential-ledger { issuer: issuer })))
)

;; Get current minting rate
(define-read-only (get-minting-rate)
  (var-get minting-rate)
)

;; Get total minted credentials
(define-read-only (get-total-credentials)
  (var-get total-credentials)
)

;; Check forge status
(define-read-only (is-forge-active)
  (var-get forge-active)
)

;; Get forge statistics
(define-read-only (get-forge-stats)
  {
    admin: FORGE_ADMIN,
    total-credentials: (var-get total-credentials),
    current-rate: (var-get minting-rate),
    active: (var-get forge-active)
  }
)

;; Private Functions

;; Helper for batch minting
(define-private (forge-single-credential (proof-id (buff 32)) (credential-title (string-ascii 256)))
  (let
    (
      (current-height block-height)
      (current-timestamp (unwrap-panic (get-block-info? time current-height)))
    )
    (if (is-none (map-get? minted-credentials { proof-id: proof-id }))
      (begin
        (map-set minted-credentials
          { proof-id: proof-id }
          {
            issuer: tx-sender,
            minted-timestamp: current-timestamp,
            blockchain-height: current-height,
            credential-title: credential-title,
            rate-applied: (var-get minting-rate)
          }
        )
        (map-set credential-authority
          { proof-id: proof-id }
          { authority: tx-sender }
        )
        (map-set issuer-credential-ledger
          { issuer: tx-sender }
          { issued: (+ (get-issuer-total tx-sender) u1) }
        )
        (var-set total-credentials (+ (var-get total-credentials) u1))
        { minted: true, proof: proof-id }
      )
      { minted: false, proof: proof-id }
    )
  )
)

;; Validation Functions

;; Validate proof ID format
(define-read-only (is-valid-proof (proof-id (buff 32)))
  (and 
    (> (len proof-id) u0)
    (is-eq (len proof-id) u32)
  )
)

;; Get issuer analytics
(define-read-only (get-issuer-analytics (issuer principal))
  {
    credentials-issued: (get-issuer-total issuer),
    total-fees-paid: (* (get-issuer-total issuer) (var-get minting-rate))
  }
)