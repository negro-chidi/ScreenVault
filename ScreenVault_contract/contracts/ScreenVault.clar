;; title: ScreenVault
;; version: 1.0.0
;; summary: Tokenized registry for film screenplay ownership and decentralized adaptation rights management
;; description: A smart contract that enables creators to register screenplays as NFTs,
;; manage ownership, and grant/trade adaptation rights in a decentralized manner.

;; traits
;;

;; token definitions
;; Define NFT for screenplay ownership
(define-non-fungible-token screenplay uint)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-not-owner (err u103))
(define-constant err-invalid-rights (err u104))
(define-constant err-rights-already-granted (err u105))
(define-constant err-rights-not-granted (err u106))
(define-constant err-unauthorized (err u107))

;; data vars
;;
(define-data-var screenplay-id-nonce uint u0)

;; data maps
;;
;; Map screenplay ID to metadata
(define-map screenplay-metadata
    uint
    {
        title: (string-ascii 100),
        author: principal,
        registration-date: uint,
        ipfs-hash: (string-ascii 100),
        genre: (string-ascii 50)
    }
)

;; Map screenplay ID to adaptation rights status
(define-map adaptation-rights
    { screenplay-id: uint, rights-type: (string-ascii 30) }
    {
        granted-to: principal,
        granted-date: uint,
        expiry-date: (optional uint),
        exclusive: bool
    }
)

;; Map to track available rights types for a screenplay
(define-map available-rights-types
    uint
    (list 10 (string-ascii 30))
)

;; public functions
;;

;; Register a new screenplay
(define-public (register-screenplay
    (title (string-ascii 100))
    (ipfs-hash (string-ascii 100))
    (genre (string-ascii 50)))
    (let
        (
            (new-id (+ (var-get screenplay-id-nonce) u1))
        )
        ;; Mint NFT to sender
        (try! (nft-mint? screenplay new-id tx-sender))

        ;; Store metadata
        (map-set screenplay-metadata new-id {
            title: title,
            author: tx-sender,
            registration-date: stacks-block-height,
            ipfs-hash: ipfs-hash,
            genre: genre
        })

        ;; Initialize available rights types
        (map-set available-rights-types new-id
            (list "film" "tv-series" "streaming" "theatrical" "documentary" "animation" "remake" "sequel" "prequel" "adaptation"))

        ;; Increment nonce
        (var-set screenplay-id-nonce new-id)

        (ok new-id)
    )
)

;; Transfer screenplay ownership
(define-public (transfer-screenplay (screenplay-id uint) (recipient principal))
    (let
        (
            (owner (unwrap! (nft-get-owner? screenplay screenplay-id) err-not-found))
        )
        (asserts! (is-eq tx-sender owner) err-not-owner)
        (try! (nft-transfer? screenplay screenplay-id tx-sender recipient))
        (ok true)
    )
)

;; Grant adaptation rights
(define-public (grant-adaptation-rights
    (screenplay-id uint)
    (rights-type (string-ascii 30))
    (grantee principal)
    (expiry-date (optional uint))
    (exclusive bool))
    (let
        (
            (owner (unwrap! (nft-get-owner? screenplay screenplay-id) err-not-found))
            (rights-key { screenplay-id: screenplay-id, rights-type: rights-type })
        )
        ;; Verify sender is the owner
        (asserts! (is-eq tx-sender owner) err-not-owner)

        ;; Check if rights already granted
        (asserts! (is-none (map-get? adaptation-rights rights-key)) err-rights-already-granted)

        ;; Grant rights
        (map-set adaptation-rights rights-key {
            granted-to: grantee,
            granted-date: stacks-block-height,
            expiry-date: expiry-date,
            exclusive: exclusive
        })

        (ok true)
    )
)

;; Revoke adaptation rights (only owner can revoke)
(define-public (revoke-adaptation-rights
    (screenplay-id uint)
    (rights-type (string-ascii 30)))
    (let
        (
            (owner (unwrap! (nft-get-owner? screenplay screenplay-id) err-not-found))
            (rights-key { screenplay-id: screenplay-id, rights-type: rights-type })
        )
        ;; Verify sender is the owner
        (asserts! (is-eq tx-sender owner) err-not-owner)

        ;; Check if rights exist
        (asserts! (is-some (map-get? adaptation-rights rights-key)) err-rights-not-granted)

        ;; Revoke rights
        (map-delete adaptation-rights rights-key)

        (ok true)
    )
)

;; Transfer adaptation rights to another party
(define-public (transfer-adaptation-rights
    (screenplay-id uint)
    (rights-type (string-ascii 30))
    (new-grantee principal)
    (new-expiry (optional uint)))
    (let
        (
            (rights-key { screenplay-id: screenplay-id, rights-type: rights-type })
            (current-rights (unwrap! (map-get? adaptation-rights rights-key) err-rights-not-granted))
        )
        ;; Verify sender is the current rights holder
        (asserts! (is-eq tx-sender (get granted-to current-rights)) err-unauthorized)

        ;; Transfer rights
        (map-set adaptation-rights rights-key
            (merge current-rights {
                granted-to: new-grantee,
                granted-date: stacks-block-height,
                expiry-date: new-expiry
            })
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get screenplay metadata
(define-read-only (get-screenplay-metadata (screenplay-id uint))
    (map-get? screenplay-metadata screenplay-id)
)

;; Get screenplay owner
(define-read-only (get-screenplay-owner (screenplay-id uint))
    (ok (nft-get-owner? screenplay screenplay-id))
)

;; Get adaptation rights info
(define-read-only (get-adaptation-rights
    (screenplay-id uint)
    (rights-type (string-ascii 30)))
    (map-get? adaptation-rights { screenplay-id: screenplay-id, rights-type: rights-type })
)

;; Check if rights are active (not expired)
(define-read-only (are-rights-active
    (screenplay-id uint)
    (rights-type (string-ascii 30)))
    (match (map-get? adaptation-rights { screenplay-id: screenplay-id, rights-type: rights-type })
        rights-info
            (match (get expiry-date rights-info)
                expiry (ok (<= stacks-block-height expiry))
                (ok true) ;; No expiry date means perpetual rights
            )
        (ok false) ;; Rights not granted
    )
)

;; Get current screenplay ID nonce
(define-read-only (get-screenplay-count)
    (ok (var-get screenplay-id-nonce))
)

;; Get available rights types for a screenplay
(define-read-only (get-available-rights-types (screenplay-id uint))
    (map-get? available-rights-types screenplay-id)
)

;; Verify if an address has specific rights
(define-read-only (verify-rights-holder
    (screenplay-id uint)
    (rights-type (string-ascii 30))
    (address principal))
    (match (map-get? adaptation-rights { screenplay-id: screenplay-id, rights-type: rights-type })
        rights-info (ok (is-eq (get granted-to rights-info) address))
        (ok false)
    )
)

;; private functions
;;
