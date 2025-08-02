# Decentralized Food Safety Inspection and Public Health Protection Network

A comprehensive blockchain-based system for managing food safety inspections, certifications, and public health protection across various food service establishments.

## System Overview

This network consists of five interconnected smart contracts that work together to ensure food safety and public health protection:

### 1. Restaurant Inspection Scheduling Contract (`restaurant-inspections.clar`)
- Manages health department inspections of food service establishments
- Schedules routine and complaint-driven inspections
- Tracks inspection results and compliance scores
- Maintains restaurant licensing and permit status

### 2. Foodborne Illness Investigation Contract (`illness-investigations.clar`)
- Traces contamination sources and prevents widespread food poisoning
- Links illness reports to potential food sources
- Manages investigation workflows and evidence collection
- Coordinates with health departments for outbreak response

### 3. Food Handler Certification Contract (`handler-certifications.clar`)
- Ensures food service workers receive proper safety training
- Manages certification issuance and renewal
- Tracks training completion and exam results
- Maintains worker certification status across establishments

### 4. Farmers Market Safety Oversight Contract (`farmers-market-oversight.clar`)
- Monitors food safety at local farmers markets and food vendors
- Manages vendor permits and safety compliance
- Tracks product testing and quality assurance
- Coordinates seasonal market operations

### 5. School Cafeteria Inspection Contract (`school-cafeteria-inspections.clar`)
- Ensures student meals are prepared in safe and sanitary conditions
- Manages specialized school food safety requirements
- Tracks nutritional compliance alongside safety standards
- Coordinates with education departments and health authorities

## Key Features

### Transparency and Accountability
- All inspection results are publicly accessible
- Immutable record of safety violations and corrections
- Real-time compliance tracking across all establishments

### Automated Compliance Monitoring
- Smart contract-based violation tracking
- Automated permit suspension for critical violations
- Integration with certification renewal systems

### Public Health Protection
- Rapid response to foodborne illness outbreaks
- Cross-referencing of illness reports with establishment inspections
- Preventive measures through predictive analytics

### Multi-Stakeholder Coordination
- Health departments, restaurant owners, workers, and the public
- Streamlined communication and reporting processes
- Standardized safety protocols across different establishment types

## Contract Architecture

Each contract maintains its own data structures while providing interfaces for cross-system coordination:

- **Establishments Registry**: Central database of all food service locations
- **Inspector Management**: Certified inspector credentials and assignments
- **Violation Tracking**: Standardized violation codes and severity levels
- **Certification Systems**: Worker and establishment certification management
- **Public Reporting**: Transparent access to safety information

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Stacks wallet for contract deployment

### Installation

1. Clone the repository
2. Install dependencies: `npm install`
3. Run tests: `npm test`
4. Deploy contracts: `clarinet deploy`

### Testing

The system includes comprehensive test suites for each contract:
- Unit tests for individual contract functions
- Integration tests for cross-contract workflows
- Edge case testing for error handling

### Usage Examples

#### Schedule a Restaurant Inspection
\`\`\`clarity
(contract-call? .restaurant-inspections schedule-inspection
u1 ;; establishment-id
u1704067200 ;; inspection-date (timestamp)
"routine" ;; inspection-type
)
\`\`\`

#### Report a Foodborne Illness
\`\`\`clarity
(contract-call? .illness-investigations report-illness
"food-poisoning" ;; illness-type
u1 ;; suspected-establishment-id
u1704067200 ;; onset-date
"Symptoms: nausea, vomiting" ;; description
)
\`\`\`

#### Issue Food Handler Certification
\`\`\`clarity
(contract-call? .handler-certifications issue-certification
'SP1ABCD... ;; worker-principal
"food-safety-basic" ;; certification-type
u1735689600 ;; expiration-date
)
\`\`\`

## Security Considerations

- All contracts implement proper access controls
- Critical functions require authorized inspector or health department principals
- Data integrity maintained through validation checks
- Emergency procedures for critical health threats

## Contributing

Please read our contributing guidelines and submit pull requests for any improvements.

## License

This project is licensed under the MIT License - see the LICENSE file for details.
