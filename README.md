# Commercial Building Backflow Preventer Testing

A blockchain-based water safety platform for scheduling annual backflow preventer tests, coordinating certified testers, documenting test results, tracking repairs, and protecting public water supply integrity.

## Overview

This smart contract system enables commercial property managers and water utilities to manage the complete lifecycle of backflow prevention device testing, ensuring compliance with water safety regulations and preventing contamination of potable water supplies through transparent, immutable record-keeping.

## Features

### Testing Schedule Management
- **Annual Test Tracking**: Automated monitoring of required annual testing dates
- **Building Registration**: Maintain comprehensive records of commercial properties and installed devices
- **Device Inventory**: Track all backflow prevention assemblies by type, location, and serial number
- **Deadline Notifications**: Proactive alerts for upcoming and overdue testing requirements

### Tester Coordination
- **Certified Tester Registry**: Maintain list of qualified and certified backflow testers
- **Assignment Management**: Coordinate tester scheduling and job assignments
- **Certification Tracking**: Monitor tester credentials and expiration dates
- **Performance Metrics**: Track completion rates and quality indicators

### Test Results Documentation
- **Comprehensive Reporting**: Document complete test results with pass/fail status
- **Field Measurements**: Record differential pressure readings and valve performance
- **Photo Documentation**: Store image hashes for visual inspection records
- **Regulatory Compliance**: Ensure all required data points captured per local codes

### Repair Management
- **Failure Tracking**: Document all failed tests and required corrective actions
- **Repair Scheduling**: Coordinate repair work and follow-up testing
- **Parts Replacement**: Track component replacements and device maintenance
- **Verification Testing**: Ensure proper functionality after repairs completed

### Water Supply Protection
- **Contamination Prevention**: Early detection of cross-connection risks
- **Public Health Safeguards**: Protect municipal water supply from backflow contamination
- **Compliance Reporting**: Generate reports for water utility and health department oversight
- **Risk Assessment**: Identify high-risk installations requiring enhanced monitoring

## Smart Contracts

### backflow-testing-coordinator
The core contract managing all backflow testing operations including scheduling, tester coordination, result documentation, repair tracking, and compliance reporting.

**Key Functions:**
- Register commercial buildings and backflow devices
- Schedule and assign annual testing
- Document comprehensive test results
- Track repair requirements and completion
- Generate compliance reports for authorities

## Technical Architecture

### Data Structures
- **Building Registry**: Property information and device inventory
- **Testing Schedule**: Annual test requirements and completion status
- **Tester Database**: Certified professional credentials and availability
- **Test Results**: Complete inspection data and pass/fail determination
- **Repair Records**: Failure documentation and corrective action tracking

### Access Control
- **Property Managers**: Building registration and device information
- **Certified Testers**: Test result submission and field documentation
- **Utility Staff**: Compliance monitoring and reporting
- **Health Inspectors**: Read-only access for public health oversight

## Use Cases

1. **Annual Testing Scheduling**: System automatically identifies buildings due for testing and coordinates tester assignments
2. **Test Execution**: Certified testers document field measurements and determine pass/fail status
3. **Failure Management**: Failed devices trigger repair workflows with tracking through re-testing
4. **Compliance Reporting**: Utilities generate reports showing community-wide compliance rates
5. **Risk Monitoring**: Health departments identify high-risk installations for priority inspection

## Benefits

- **Public Health Protection**: Prevents contaminated water from entering municipal supply
- **Regulatory Compliance**: Ensures adherence to local and federal water safety codes
- **Transparent Records**: Immutable documentation for audits and liability protection
- **Efficient Coordination**: Streamlined scheduling reduces administrative overhead
- **Early Detection**: Identifies failing devices before contamination incidents occur

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Understanding of backflow prevention and water safety regulations

### Installation
```bash
# Clone the repository
git clone <repository-url>

# Navigate to project directory
cd Commercial-building-backflow-preventer-testing

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Running Tests
```bash
# Run all contract tests
npm test

# Run specific test file
npm test -- backflow-testing-coordinator
```

## Development Workflow

1. **Feature Branch**: Create branches from `development` for new features
2. **Contract Development**: Write and test contract functions
3. **Validation**: Run `clarinet check` to verify syntax
4. **Testing**: Ensure comprehensive test coverage
5. **Pull Request**: Submit PR to `development` branch for review

## Compliance & Regulations

- **AWWA Standards**: Adherence to American Water Works Association guidelines
- **USC Foundation for Cross-Connection Control**: Compliance with USC testing protocols
- **Local Ordinances**: Configurable for jurisdiction-specific requirements
- **EPA Safe Drinking Water Act**: Supports federal water safety mandates

## License

MIT License - see LICENSE file for details

## Support

For issues, questions, or contributions, please open an issue in the repository.

## Roadmap

- [ ] Integration with water utility management systems
- [ ] Mobile app for field testers
- [ ] Automated email notifications for testing deadlines
- [ ] GIS mapping integration for device location tracking
- [ ] IoT sensor integration for continuous monitoring
