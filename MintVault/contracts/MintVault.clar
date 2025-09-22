;; MintVault - Collectible Digital Asset Trading Platform Smart Contract
;; A decentralized platform for creating and trading collectible digital assets NFTs on Stacks

;; Note: This contract implements SIP-009 NFT standard functions
;; For production, you would typically use: (use-trait nft-trait .nft-trait)

;; Constants
(define-constant VAULT_MANAGER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u401))
(define-constant ERR_ALREADY_EXISTS (err u402))
(define-constant ERR_NOT_FOUND (err u403))
(define-constant ERR_INSUFFICIENT_FUNDS (err u404))
(define-constant ERR_BLUEPRINT_UNAVAILABLE (err u405))
(define-constant ERR_MAX_SUPPLY_REACHED (err u406))

;; Data Variables
(define-data-var next-collectible-id uint u1)
(define-data-var vault-service-fee uint u500) ;; 5% in basis points
(define-data-var max-collectible-supply uint u10000)

;; Data Maps
(define-map collector-item-count principal uint)
(define-map collectible-metadata-link uint (string-ascii 256))
(define-map collectible-blueprint-ref uint (string-ascii 64))
(define-map collectible-mint-parameters uint uint)
(define-map collectible-owner uint principal)
(define-map collector-revenue-share uint uint) ;; Revenue share percentage in basis points

;; Digital Asset Blueprint registry
(define-map asset-blueprints (string-ascii 64) {
    designer: principal,
    blueprint-name: (string-ascii 64),
    blueprint-info: (string-ascii 256),
    mint-price: uint,
    is-available: bool
})

(define-map blueprint-mint-history (string-ascii 64) uint)

;; NFT Implementation
(define-non-fungible-token mintvault-nft uint)

;; Get last token ID
(define-read-only (get-latest-collectible-id)
    (ok (- (var-get next-collectible-id) u1))
)

;; Get token URI
(define-read-only (get-collectible-metadata-link (collectible-id uint))
    (ok (map-get? collectible-metadata-link collectible-id))
)

;; Get NFT owner
(define-read-only (get-collectible-holder (collectible-id uint))
    (ok (nft-get-owner? mintvault-nft collectible-id))
)

;; Transfer NFT
(define-public (transfer-collectible (collectible-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) ERR_UNAUTHORIZED)
        (asserts! (is-some (nft-get-owner? mintvault-nft collectible-id)) ERR_NOT_FOUND)
        (nft-transfer? mintvault-nft collectible-id sender recipient)
    )
)

;; Register a new digital asset creation blueprint
(define-public (register-asset-blueprint 
    (blueprint-id (string-ascii 64))
    (blueprint-name (string-ascii 64))
    (blueprint-info (string-ascii 256))
    (mint-price uint))
    (let ((existing-blueprint (map-get? asset-blueprints blueprint-id)))
        (asserts! (is-none existing-blueprint) ERR_ALREADY_EXISTS)
        (ok (map-set asset-blueprints blueprint-id {
            designer: tx-sender,
            blueprint-name: blueprint-name,
            blueprint-info: blueprint-info,
            mint-price: mint-price,
            is-available: true
        }))
    )
)

;; Get asset blueprint details
(define-read-only (get-asset-blueprint (blueprint-id (string-ascii 64)))
    (map-get? asset-blueprints blueprint-id)
)

;; Mint a new collectible digital asset NFT
(define-public (mint-collectible 
    (blueprint-id (string-ascii 64))
    (mint-parameters uint)
    (metadata-link (string-ascii 256))
    (collector-revenue-percentage uint))
    (let (
        (collectible-id (var-get next-collectible-id))
        (blueprint-data (unwrap! (map-get? asset-blueprints blueprint-id) ERR_BLUEPRINT_UNAVAILABLE))
        (blueprint-cost (get mint-price blueprint-data))
        (blueprint-designer (get designer blueprint-data))
        (vault-portion (/ (* blueprint-cost (var-get vault-service-fee)) u10000))
        (designer-portion (- blueprint-cost vault-portion))
    )
        ;; Check if max supply reached
        (asserts! (< collectible-id (var-get max-collectible-supply)) ERR_MAX_SUPPLY_REACHED)
        
        ;; Check if blueprint is available
        (asserts! (get is-available blueprint-data) ERR_BLUEPRINT_UNAVAILABLE)
        
        ;; Check if revenue share is valid (max 10%)
        (asserts! (<= collector-revenue-percentage u1000) ERR_UNAUTHORIZED)
        
        ;; Process payment to blueprint designer and vault
        (if (> blueprint-cost u0)
            (begin
                (try! (stx-transfer? designer-portion tx-sender blueprint-designer))
                (try! (stx-transfer? vault-portion tx-sender VAULT_MANAGER))
            )
            true
        )
        
        ;; Mint the NFT collectible
        (try! (nft-mint? mintvault-nft collectible-id tx-sender))
        
        ;; Store collectible metadata
        (map-set collectible-metadata-link collectible-id metadata-link)
        (map-set collectible-blueprint-ref collectible-id blueprint-id)
        (map-set collectible-mint-parameters collectible-id mint-parameters)
        (map-set collectible-owner collectible-id tx-sender)
        (map-set collector-revenue-share collectible-id collector-revenue-percentage)
        
        ;; Update tracking counters
        (var-set next-collectible-id (+ collectible-id u1))
        (map-set blueprint-mint-history blueprint-id 
            (+ (default-to u0 (map-get? blueprint-mint-history blueprint-id)) u1))
        (map-set collector-item-count tx-sender 
            (+ (default-to u0 (map-get? collector-item-count tx-sender)) u1))
        
        (ok collectible-id)
    )
)

;; Get collectible metadata and details
(define-read-only (get-collectible-details (collectible-id uint))
    (let (
        (blueprint-id (map-get? collectible-blueprint-ref collectible-id))
        (mint-parameters (map-get? collectible-mint-parameters collectible-id))
        (item-owner (map-get? collectible-owner collectible-id))
        (revenue-share (map-get? collector-revenue-share collectible-id))
    )
        (ok {
            blueprint: blueprint-id,
            parameters: mint-parameters,
            owner: item-owner,
            revenue: revenue-share
        })
    )
)

;; Get collector's item count
(define-read-only (get-collector-item-count (collector principal))
    (default-to u0 (map-get? collector-item-count collector))
)

;; Get blueprint mint statistics
(define-read-only (get-blueprint-mint-stats (blueprint-id (string-ascii 64)))
    (default-to u0 (map-get? blueprint-mint-history blueprint-id))
)

;; Admin function to update vault service fee
(define-public (update-vault-service-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender VAULT_MANAGER) ERR_UNAUTHORIZED)
        (asserts! (<= new-fee u2000) ERR_UNAUTHORIZED) ;; Max 20%
        (ok (var-set vault-service-fee new-fee))
    )
)

;; Admin function to toggle blueprint availability
(define-public (toggle-blueprint-availability (blueprint-id (string-ascii 64)))
    (let ((blueprint-data (unwrap! (map-get? asset-blueprints blueprint-id) ERR_BLUEPRINT_UNAVAILABLE)))
        (asserts! (or 
            (is-eq tx-sender VAULT_MANAGER) 
            (is-eq tx-sender (get designer blueprint-data))
        ) ERR_UNAUTHORIZED)
        (ok (map-set asset-blueprints blueprint-id 
            (merge blueprint-data { is-available: (not (get is-available blueprint-data)) })
        ))
    )
)

;; Get vault statistics
(define-read-only (get-vault-analytics)
    (ok {
        total-collectibles-minted: (- (var-get next-collectible-id) u1),
        max-collectible-supply: (var-get max-collectible-supply),
        current-vault-service-fee: (var-get vault-service-fee)
    })
)