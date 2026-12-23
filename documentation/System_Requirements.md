System Requirements
==========

## Functional soft requirements

The application provides the following functionalities:

| Base function                                 | Subfunction                                    | Description                                                                                                                                                       |
|-----------------------------------------------|------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **Test scanning and storage**                 |                                                | *The application allows users to scan blood tests and store them in a secure database. *                                                                          |
|                                               | Image and PDF data extraction                  | *The application can extract relevant data from images and PDFs of blood tests.*                                                                                  |
|                                               | OCR based data extraction                      | *The application uses Optical Character Recognition (OCR) technology to extract data from scanned blood tests.*                                                   |
|                                               | Panel for reviewing and correcting blood tests | *The application provides a panel for users to review and correct any errors in the extracted data from blood tests.*                                             |
|                                               | Reference range validation                     | *The application validates the extracted data against reference ranges to ensure accuracy (Low, Normal, High).*                                                   |
|                                               | Manual data entry                              | *The application allows users to manually enter blood test data.*                                                                                                 |
| **Statistics, data visualization and trends** |                                                | *The application provides statistical analysis, data visualization, and trend tracking based on the stored blood test data to provide insights for the user.*     |
|                                               | Timeline view of blood tests                   | *The application provides a timeline view of the user's blood tests to track changes over time.*                                                                  |
|                                               | Difference view of blood tests                 | *The application provides a difference view of the user's blood tests to highlight changes between tests.*                                                        |
|                                               | Blood test history                             | *The application provides a history of the user's blood tests (letting the user see their past results).*                                                         |
| **AI based suggestions**                      |                                                | *The application provides AI-based suggestions and recommendations based on the user's blood test data to help users make informed decisions about their health.* |
|                                               | Tailored lifestyle recommendations             | *The application provides personalized lifestyle recommendations.*                                                                                                |
|                                               | Referral to a specialist                       | *The application can suggest referrals to specialists.*                                                                                                           |
|                                               | Anonymized AI integration                      | *The application integrates with AI systems in an anonymized manner to ensure user privacy and data security.*                                                    |
| **User profile and access management**        |                                                | *The application allows users to manage their profiles and control access to their data.*                                                                         |
|                                               | Safe registration and login                    | *The application provides secure registration and login processes.*                                                                                               |
|                                               | ata protection and consent declaration         | *The application ensures data protection and requires user consent for data usage.*                                                                               |

## Functional role-functionality matrix
Roles: [Data_Structure.md](data/Data_Structure.md)

| | ADMIN | PATIENT | LICENSED_PERSONA |
|-----------------------------------------------|--|---------|------------------|
| **Test scanning and storage**                 |  | X       |                  |
| Image and PDF data extraction                 |  | X       |                  |
| OCR based data extraction                     |  | X       |                  |
| Panel for reviewing and correcting blood tests|  | X       |                  |
| Reference range validation                    |  | X       |                  |
| Manual data entry                             |  | X       |                  |
| **Statistics, data visualization and trends** |  | X       | X                |
| Timeline view of blood tests                  |  | X       | X                |
| Difference view of blood tests                |  | X       | X                |
| Blood test history                            |  | X       | X                |
| **AI based suggestions**                      |  | X       | X                |
| Tailored lifestyle recommendations            |  | X       | X                |
| Referral to a specialist                      |  | X       | X                |
| Anonymized AI integration                     |  | X       | X                |
| **User profile and access management**        |  | X       | X                |
| Safe registration and login                   |  | X       | X                |
| Data protection and consent declaration       |  | X       | X                |

### Licensed_persona services

- Can register or login to the system using Google services or basic auth
- Can request licensed_persona role from the admin, and the admin can grant or revoke the role
- Can send requests to patient to access their data
- Can read patient data, if the patient has granted access to the licensed_persona
- Can read their own data, and update their own profile
- Can read their own patients, and update their own patients' data, if the patient has granted access to the
  licensed_persona

### Patient services

- Can register or login to the system using Google services or basic auth
- Can read their own data and update their own profile.
- Can read their list of licensed_personas to whom they have granted access to their data, and revoke access if needed.
- Can add new bloodtests, remove bloodtests, and update their existing bloodtests.
- Can read statistics and AI suggestions based on their bloodtests.

### Admin services

- Is pre-configured with admin role.
- Can approve or revoke licensed_persona registrations.
- Can login.
- Can read their list of licensed_personas to whom they have granted access to their data, and revoke access if needed.
- Can add new bloodtests, remove bloodtests, and update their existing bloodtests.
- Can read statistics and AI suggestions based on their bloodtests.

# Non-functional requirements

## Authentication and authorization

The application uses **Google services** and basic auth for authentication (“Who is the user?”). And **the backend
handles authorization**  (“What can the user do?”).

The application complies with the FHIR v5.0.0 standard and uses the Observation resource to store bloodtests.

