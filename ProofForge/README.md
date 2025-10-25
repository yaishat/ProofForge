# ProofForge 

**Decentralized Academic Credential Minting on Stacks Blockchain**

ProofForge revolutionizes academic credential verification by minting immutable, blockchain-verified certificates. Universities, institutions, and educators can issue tamper-proof academic achievements that last forever.

##  Key Features

- **Immutable Credential Minting**: Issue permanent academic credentials on blockchain
- **Instant Verification**: Anyone can validate credentials in seconds
- **Authority Control**: Only issuers can update their credential titles
- **Batch Processing**: Mint up to 10 credentials simultaneously
- **Transparent Pricing**: Clear, predictable minting costs
- **Lifetime Validity**: Credentials never expire or disappear

##  Perfect For

- University diplomas and degrees
- Professional certifications
- Course completion certificates
- Academic achievements
- Training program credentials
- Skill verification documents

## 🔧 Main Functions

### Credential Issuance

- `mint-credential`: Create a single verifiable credential
- `validate-credential`: Verify any credential's authenticity
- `update-title`: Modify credential title (issuer only)
- `batch-mint`: Issue multiple credentials at once

### Information Retrieval

- `get-credential-info`: Fetch complete credential details
- `get-credential-authority`: Identify the credential issuer
- `is-credential-minted`: Quick existence check
- `get-issuer-total`: Count credentials issued by an entity
- `get-minting-rate`: Current cost per credential
- `get-forge-stats`: Complete platform statistics

### Administrative Controls

- `set-minting-rate`: Adjust minting fees (admin only)
- `toggle-forge`: Enable/disable platform (admin only)
- `withdraw-earnings`: Extract accumulated fees (admin only)

##  Pricing

- Default minting rate: **2.0 STX** per credential
- Batch minting: Linear scaling (2 STX × quantity)
- Verification: **Always free**

## 🚀 Quick Start Guide

### For Educational Institutions

1. Prepare your credential data (name, date, achievement details)
2. Generate a unique proof-id (SHA-256 hash recommended)
3. Call `mint-credential` with proof-id and title
4. Share the proof-id with your graduate
5. Anyone can now verify the credential anytime

### Example Minting

```clarity
(contract-call? .proofforge mint-credential 
  0xabcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890
  "Master of Science in Computer Engineering - 2025")
```

### Example Verification

```clarity
(contract-call? .proofforge validate-credential 
  0xabcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890)
```

##  Security Architecture

- **One-time Minting**: Each proof-id can only be minted once
- **Authority Verification**: Only issuers can modify their credentials
- **Immutable Records**: Timestamp and issuer data cannot be changed
- **Admin Safeguards**: Emergency controls for platform integrity
- **Public Transparency**: All credentials are publicly verifiable

##  Analytics & Tracking

Track your issuance activity:
- Total credentials minted globally
- Individual issuer statistics
- Total investment per institution
- Real-time platform status

##  Technical Specifications

- **Platform**: Stacks Blockchain
- **Language**: Clarity Smart Contract
- **Proof Format**: 32-byte buffer (supports SHA-256)
- **Title Length**: Up to 256 ASCII characters
- **Batch Capacity**: 10 credentials per transaction
- **Gas Efficiency**: Optimized for low transaction costs

##  Verification Process

Any party can verify a credential:
1. Obtain the proof-id from the credential holder
2. Call `validate-credential` with the proof-id
3. Receive instant verification with issuer details
4. Confirm timestamp and blockchain height

**No registration or fees required for verification!**

##  Development Roadmap

- [ ] Multi-issuer credentials (co-signed degrees)
- [ ] Credential revocation mechanism
- [ ] Rich metadata support (GPA, honors, etc.)
- [ ] Credential transfer for name changes
- [ ] API integration for institutional systems
- [ ] Mobile verification app

##  Use Cases

### Universities
Issue tamper-proof diplomas that graduates can share with employers worldwide.

### Bootcamps & Training Centers
Provide verifiable proof of course completion that stands out in job applications.

### Professional Organizations
Mint certification credentials that members can showcase proudly.

### Online Learning Platforms
Give learners blockchain-verified certificates they can trust.

## 📝 Best Practices

1. **Use descriptive titles**: Include institution name, credential type, and year
2. **Generate unique proof-ids**: Use SHA-256 hashing for security
3. **Keep records**: Store proof-ids securely for future reference
4. **Verify before re-issuing**: Check if a credential already exists
5. **Batch when possible**: Save on transaction fees with batch minting

## ⚠️ Important Notes

- ProofForge stores proof-ids and metadata, not actual diploma images
- Institutions are responsible for maintaining credential design files
- The blockchain provides proof of issuance and timestamp
- Credentials cannot be deleted once minted (by design)
