# Commercial Elevator Annual Inspection System

A blockchain-based building safety platform for scheduling state elevator inspections, coordinating repairs, and maintaining operating permits.

## Overview

This smart contract system provides a decentralized solution for managing commercial elevator safety inspections and compliance. It ensures buildings maintain current operating permits through timely annual inspections, tracks required repairs, and coordinates remediation efforts to maintain public safety standards.

## Key Features

### Inspection Scheduling
- **Annual Inspection Tracking**: Maintains schedule of required annual safety inspections
- **Automated Reminders**: Tracks inspection due dates and upcoming deadlines
- **Inspector Assignment**: Coordinates certified inspector assignments to elevators
- **Multi-elevator Management**: Supports buildings with multiple elevator units

### Repair Coordination
- **Deficiency Tracking**: Documents all safety deficiencies identified during inspections
- **Repair Requirements**: Tracks mandatory repairs with priority levels
- **Contractor Management**: Coordinates qualified contractor assignments
- **Completion Verification**: Validates repair completion and re-inspection

### Permit Management
- **Operating Permit Status**: Maintains current permit status for each elevator
- **Expiration Tracking**: Monitors permit expiration dates
- **Renewal Coordination**: Facilitates permit renewal upon successful inspection
- **Compliance Documentation**: Maintains immutable compliance records

### Code Compliance
- **Safety Standard Verification**: Ensures elevators meet current building codes
- **Violation Documentation**: Records code violations requiring remediation
- **Compliance History**: Tracks historical compliance performance
- **Regulatory Reporting**: Supports state and local reporting requirements

## System Architecture

### Core Components

1. **Elevator Registry**
   - Building and elevator identification
   - Equipment specifications and capacity
   - Installation date and service history
   - Current operational status

2. **Inspection Management**
   - Scheduled inspection tracking
   - Inspector certification verification
   - Inspection report storage
   - Deficiency documentation

3. **Repair Coordination**
   - Work order generation
   - Contractor assignment
   - Progress tracking
   - Completion certification

4. **Permit Administration**
   - Permit issuance and renewal
   - Expiration monitoring
   - Certificate generation
   - Compliance status tracking

## Smart Contract Features

### Data Management
- Immutable inspection records
- Repair work order tracking
- Permit status management
- Historical compliance data

### Access Control
- Building owner authorization
- Inspector certification verification
- Contractor qualification management
- Regulatory authority oversight

### Compliance Monitoring
- Inspection due date tracking
- Permit expiration alerts
- Code compliance verification
- Violation remediation tracking

## Use Cases

### For Building Owners
- Schedule required annual inspections
- Track inspection due dates
- Coordinate necessary repairs
- Maintain valid operating permits
- Document compliance history

### For Certified Inspectors
- Access assigned inspection schedules
- Document inspection findings
- Report safety deficiencies
- Verify repair completion
- Issue compliance certificates

### For Maintenance Contractors
- Receive repair work assignments
- Access deficiency details
- Document repair activities
- Request completion verification
- Track service history

### For Regulatory Authorities
- Monitor inspection compliance
- Track permit status across jurisdictions
- Identify non-compliant buildings
- Generate compliance reports
- Enforce safety regulations

## Technical Specifications

- **Blockchain**: Stacks blockchain using Clarity smart contracts
- **Data Storage**: On-chain storage for inspection records and permit status
- **Access Control**: Role-based authorization for stakeholders
- **Compliance**: Automated tracking of regulatory requirements

## Benefits

### Public Safety
- Ensures elevators meet safety standards
- Prevents accidents through regular inspections
- Maintains equipment reliability
- Protects building occupants

### Building Owner Protection
- Demonstrates due diligence
- Reduces liability exposure
- Maintains property value
- Avoids regulatory penalties

### Operational Efficiency
- Streamlines inspection scheduling
- Coordinates repair workflows
- Reduces administrative overhead
- Maintains compliance documentation

### Regulatory Compliance
- Meets state inspection requirements
- Maintains current operating permits
- Provides audit trails
- Supports enforcement actions

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for deployment
- Building owner credentials

### Installation
```bash
# Clone the repository
git clone https://github.com/olasukanmihenry/Commercial-elevator-annual-inspection.git

# Navigate to project directory
cd Commercial-elevator-annual-inspection

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Testing
```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/elevator-inspection-coordinator_test.ts
```

## Contract Structure

- `contracts/elevator-inspection-coordinator.clar` - Main contract for inspection scheduling and permit management

## Security Considerations

- Building ownership verification required for elevator registration
- Inspector certification validated before assignments
- Repair completion requires verification before permit renewal
- All compliance records stored immutably
- Regulatory authorities have oversight access

## Future Enhancements

- Integration with elevator maintenance systems
- Predictive maintenance analytics
- Mobile inspector applications
- Automated permit renewal
- Real-time violation notifications
- Multi-jurisdiction support

## Compliance & Regulations

This system supports compliance with:
- State elevator safety codes
- ASME A17.1 Safety Code for Elevators and Escalators
- Local building department requirements
- Insurance inspection requirements

## License

This project is designed for commercial building safety compliance.

## Support

For technical support, please open an issue in the GitHub repository.

## Disclaimer

This system facilitates compliance tracking but does not replace professional inspection services or regulatory oversight. Building owners remain responsible for maintaining elevator safety and compliance with all applicable regulations.
