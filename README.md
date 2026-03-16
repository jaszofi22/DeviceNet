
DeviceNet is a comprehensive blockchain-based medical device registry designed to track implants, devices, and recalls with complete transparency. The system ensures patient safety through transparent device lifecycle management on the Stacks blockchain using Clarity smart contracts.

## ✨ Key Features

### 🔍 Device Tracking
- **Complete Lifecycle Management**: Track medical devices from manufacturing to implantation and removal
- **Serial Number Tracking**: Unique device identification and traceability
- **Real-time Status Updates**: Active, recalled, expired, or removed device statuses

### 🏥 Multi-Entity Support
- **Hospitals**: Accredited medical facilities with authorized personnel
- **Manufacturers**: Licensed device manufacturers with certification levels
- **Patients**: Secure patient records with consent management
- **Surgeons**: Authorized medical professionals with proper licensing

### ⚠️ Recall Management
- **Instant Recall Notifications**: Immediate device recall tracking and notification system
- **Lot Number Tracking**: Batch-based recall management for affected devices
- **Severity Levels**: Risk-based recall categorization system
- **FDA Integration**: FDA approval numbers and recall number tracking

### 📊 Reporting & Analytics
- **Real-time Statistics**: Track total devices, active implants, and recalls
- **Patient History**: Complete device implantation history per patient
- **Manufacturer Analytics**: Device performance and recall statistics

## 🏗️ Architecture

### Smart Contract: `device-registry.clar`

The core contract manages:
- Device registration and lifecycle tracking
- Patient registration and consent management
- Hospital and manufacturer authorization
- Recall issuance and tracking
- Access control and permissions

### Data Models

#### Devices
- Serial numbers, device types, and manufacturing details
- FDA approval numbers and lot tracking
- Patient implantation records
- Current status and risk levels

#### Patients
- Secure patient identifiers (no PII stored on-chain)
- Medical record hashes for integrity verification
- Emergency contact information
- Consent management

#### Recalls
- Device type and manufacturer identification
- Affected lot numbers and severity levels
- FDA recall numbers and corrective actions
- Real-time recall status tracking

## 🚀 Getting Started

### Prerequisites
- [Clarinet CLI](https://docs.hiro.so/clarinet) installed
- Node.js and npm for testing

### Installation

1. Clone the repository:
   ```bash
   git clone <repository-url>
   cd DeviceNet
   ```

2. Install dependencies:
   ```bash
   npm install
   ```

3. Check contract syntax:
   ```bash
   clarinet check
   ```

4. Run tests:
   ```bash
   npm test
   ```

## 📋 Usage Examples

### Register a Manufacturer
```clarity
(contract-call? .device-registry register-manufacturer
  "MediCorp Industries"
  "MC-2023-001" 
  "contact@medicorp.com"
  u3)
```

### Register a Medical Device
```clarity
(contract-call? .device-registry register-device
  "PAC-2023-001234"
  u1 ;; Pacemaker
  u1 ;; Manufacturer ID
  "CardioMax Pro"
  u20231025 ;; Manufacturing date
  u20331025 ;; Expiry date
  "LOT-001"
  u3 ;; High risk
  "FDA-12345")
```

### Implant Device in Patient
```clarity
(contract-call? .device-registry implant-device
  u1 ;; Device ID
  u1 ;; Patient ID
  u1 ;; Hospital ID
  "Routine pacemaker implantation procedure")
```

### Issue Device Recall
```clarity
(contract-call? .device-registry issue-recall
  u1 ;; Pacemaker type
  u1 ;; Manufacturer ID
  (list "LOT-001" "LOT-002")
  "Battery defect causing premature failure"
  u4 ;; Critical severity
  "FDA-RECALL-2023-001"
  "Contact manufacturer for immediate replacement")
```

## 🔒 Security Features

### Access Control
- **Contract Owner**: Can register hospitals, manufacturers, and issue recalls
- **Hospital Authorization**: Only authorized hospital personnel can register patients and perform procedures
- **Manufacturer Authorization**: Only authorized manufacturers can register devices
- **Multi-level Permissions**: Granular access control for different operations

### Data Privacy
- **Patient Privacy**: No personally identifiable information stored on-chain
- **Medical Record Hashes**: Secure verification without exposing sensitive data
- **Consent Management**: Explicit patient consent tracking

### Transparency
- **Immutable Records**: All device and recall information permanently recorded
- **Audit Trail**: Complete history of device lifecycle events
- **Public Recall Information**: Open access to safety-critical recall data

## 📊 Device Types Supported

1. **Pacemakers** - Cardiac rhythm management devices
2. **Hip Implants** - Joint replacement devices
3. **Knee Implants** - Joint replacement devices
4. **Heart Valves** - Cardiac valve replacements
5. **Stents** - Vascular support devices
6. **Cochlear Implants** - Hearing restoration devices
7. **Insulin Pumps** - Diabetes management devices
8. **Neurostimulators** - Neurological treatment devices
9. **Other** - Additional medical device categories

## 🎯 Risk Levels

- **Low Risk** (Level 1): Minimal patient safety impact
- **Medium Risk** (Level 2): Moderate safety considerations
- **High Risk** (Level 3): Significant safety implications
- **Critical Risk** (Level 4): Life-threatening potential

## 🔄 Device Status Types

- **Active**: Device is functional and in use
- **Recalled**: Device subject to safety recall
- **Expired**: Device has exceeded safe usage period
- **Removed**: Device has been surgically removed

## 🧪 Testing

The project includes comprehensive TypeScript tests using Vitest:

```bash
npm test
```

Test coverage includes:
- Device registration and lifecycle management
- Patient registration and privacy protection
- Recall issuance and tracking
- Access control and authorization
- Error handling and validation

## 📈 Statistics & Monitoring

Real-time system statistics available through the `get-statistics` function:
- Total registered devices
- Active device count
- Recalled device count
- Patient registrations
- Manufacturer registrations
- Hospital registrations
- Active recalls

## 🌐 Integration

### Healthcare Systems
- EMR/EHR integration capabilities
- Hospital information system compatibility
- Patient portal integration

### Regulatory Compliance
- FDA recall system integration
- Medical device reporting (MDR) compatibility
- International regulatory framework support

### External APIs
- Device manufacturer integration
- Regulatory database synchronization
- Healthcare provider network connectivity

## 🛠️ Development

### Project Structure
```
DeviceNet/
├── contracts/
│   └── device-registry.clar
├── tests/
│   └── device-registry.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── docs/
├── Clarinet.toml
├── package.json
└── README.md
```

### Smart Contract Functions

#### Public Functions
- `register-manufacturer` - Register device manufacturers
- `register-hospital` - Register medical facilities
- `register-patient` - Register patients with consent
- `register-device` - Register medical devices
- `implant-device` - Record device implantation
- `issue-recall` - Issue device recalls
- `update-device-status` - Update device status

#### Read-Only Functions
- `get-device` - Retrieve device information
- `get-patient` - Retrieve patient information
- `get-manufacturer` - Retrieve manufacturer information
- `get-hospital` - Retrieve hospital information
- `get-recall` - Retrieve recall information
- `get-statistics` - System-wide statistics
- `is-device-recalled` - Check recall status
- `get-patient-device-history` - Patient device history

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Review the documentation

## 🎯 Future Enhancements

- **AI-Powered Analytics**: Predictive device failure analysis
- **IoT Integration**: Real-time device monitoring capabilities
- **Multi-chain Support**: Cross-blockchain compatibility
- **Enhanced Privacy**: Zero-knowledge proof implementation
- **Mobile Applications**: Patient and provider mobile apps
- **API Gateway**: RESTful API for external integrations

---

**DeviceNet** - Securing patient safety through blockchain transparency 🔒🏥