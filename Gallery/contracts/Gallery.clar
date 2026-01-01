;; BitShift Gallery - Dynamic NFT Contract
;; A platform for NFTs that evolve based on Bitcoin blockchain events

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-listing-not-found (err u102))
(define-constant err-nft-not-found (err u103))
(define-constant err-price-mismatch (err u104))
(define-constant err-already-listed (err u105))
(define-constant err-not-listed (err u106))
(define-constant err-invalid-metadata (err u107))

;; Data Variables
(define-data-var last-token-id uint u0)
(define-data-var platform-fee-percentage uint u250) ;; 2.5% in basis points

;; NFT Definition
(define-non-fungible-token bitshift-nft uint)

;; Data Maps
(define-map token-metadata
  uint
  {
    name: (string-ascii 64),
    uri: (string-ascii 256),
    artist: principal,
    minted-at-block: uint,
    last-shift-block: uint,
    shift-count: uint,
    evolution-tier: uint
  }
)

(define-map marketplace-listings
  uint
  {
    price: uint,
    seller: principal
  }
)

(define-map dynamic-rules
  uint
  {
    shift-interval: uint, ;; blocks between shifts
    price-threshold: uint, ;; BTC price change threshold
    enabled: bool
  }
)

;; Read-only functions
(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

(define-read-only (get-token-uri (token-id uint))
  (ok (get uri (unwrap! (map-get? token-metadata token-id) err-nft-not-found)))
)

(define-read-only (get-owner (token-id uint))
  (ok (unwrap! (nft-get-owner? bitshift-nft token-id) err-nft-not-found))
)

(define-read-only (get-token-metadata (token-id uint))
  (ok (unwrap! (map-get? token-metadata token-id) err-nft-not-found))
)

(define-read-only (get-listing (token-id uint))
  (ok (unwrap! (map-get? marketplace-listings token-id) err-listing-not-found))
)

(define-read-only (get-platform-fee)
  (ok (var-get platform-fee-percentage))
)

(define-read-only (calculate-fee (price uint))
  (ok (/ (* price (var-get platform-fee-percentage)) u10000))
)

;; Private functions
(define-private (calculate-evolution-tier (shift-count uint))
  (if (>= shift-count u10)
    u3
    (if (>= shift-count u5)
      u2
      (if (>= shift-count u1)
        u1
        u0
      )
    )
  )
)

;; Public functions
(define-public (mint (name (string-ascii 64)) (uri (string-ascii 256)))
  (let
    (
      (token-id (+ (var-get last-token-id) u1))
      (current-block block-height)
    )
    (asserts! (> (len name) u0) err-invalid-metadata)
    (asserts! (> (len uri) u0) err-invalid-metadata)
    
    (try! (nft-mint? bitshift-nft token-id tx-sender))
    
    (map-set token-metadata token-id {
      name: name,
      uri: uri,
      artist: tx-sender,
      minted-at-block: current-block,
      last-shift-block: current-block,
      shift-count: u0,
      evolution-tier: u0
    })
    
    (map-set dynamic-rules token-id {
      shift-interval: u144, ;; ~1 day in Bitcoin blocks
      price-threshold: u500, ;; 5% price change
      enabled: true
    })
    
    (var-set last-token-id token-id)
    (ok token-id)
  )
)

(define-public (transfer (token-id uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) err-not-token-owner)
    (try! (nft-transfer? bitshift-nft token-id sender recipient))
    (ok true)
  )
)

(define-public (list-for-sale (token-id uint) (price uint))
  (let
    (
      (token-owner (unwrap! (nft-get-owner? bitshift-nft token-id) err-nft-not-found))
    )
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    (asserts! (is-none (map-get? marketplace-listings token-id)) err-already-listed)
    
    (map-set marketplace-listings token-id {
      price: price,
      seller: tx-sender
    })
    (ok true)
  )
)

(define-public (unlist-from-sale (token-id uint))
  (let
    (
      (listing (unwrap! (map-get? marketplace-listings token-id) err-listing-not-found))
      (token-owner (unwrap! (nft-get-owner? bitshift-nft token-id) err-nft-not-found))
    )
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    (map-delete marketplace-listings token-id)
    (ok true)
  )
)

(define-public (purchase (token-id uint))
  (let
    (
      (listing (unwrap! (map-get? marketplace-listings token-id) err-listing-not-found))
      (price (get price listing))
      (seller (get seller listing))
      (platform-fee (unwrap! (calculate-fee price) err-price-mismatch))
      (seller-amount (- price platform-fee))
    )
    ;; Transfer STX from buyer to seller
    (try! (stx-transfer? seller-amount tx-sender seller))
    
    ;; Transfer platform fee
    (try! (stx-transfer? platform-fee tx-sender contract-owner))
    
    ;; Transfer NFT
    (try! (nft-transfer? bitshift-nft token-id seller tx-sender))
    
    ;; Remove listing
    (map-delete marketplace-listings token-id)
    
    (ok true)
  )
)

(define-public (trigger-shift (token-id uint) (new-uri (string-ascii 256)))
  (let
    (
      (metadata (unwrap! (map-get? token-metadata token-id) err-nft-not-found))
      (token-owner (unwrap! (nft-get-owner? bitshift-nft token-id) err-nft-not-found))
      (new-shift-count (+ (get shift-count metadata) u1))
      (new-tier (calculate-evolution-tier new-shift-count))
    )
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    (asserts! (> (len new-uri) u0) err-invalid-metadata)
    
    (map-set token-metadata token-id (merge metadata {
      uri: new-uri,
      last-shift-block: block-height,
      shift-count: new-shift-count,
      evolution-tier: new-tier
    }))
    
    (ok new-shift-count)
  )
)

(define-public (update-dynamic-rules (token-id uint) (shift-interval uint) (price-threshold uint) (enabled bool))
  (let
    (
      (token-owner (unwrap! (nft-get-owner? bitshift-nft token-id) err-nft-not-found))
    )
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    
    (map-set dynamic-rules token-id {
      shift-interval: shift-interval,
      price-threshold: price-threshold,
      enabled: enabled
    })
    (ok true)
  )
)

(define-public (update-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set platform-fee-percentage new-fee)
    (ok true)
  )
)