# Data structure

## Roles

Roles are stored in the database and can be:
- ADMIN - identifies the admin user, that can grant or revoke roles to other users
- LICENSED_PERSONA - identifies doctors, nurses, and other medical professionals that are licensed to access patient data
- PATIENT - identifies patients that are registered to the system and can access their own data

## User
- hc_id: healthcare id - unique identifier for the user
- first_name: user's first name
- last_name: user's last name
- date_of_birth: user's date of birth
- gender: user's gender
- email: user's email address
- role: user's role in the system (ADMIN, LICENSED_PERSONA, PATIENT)

## Role
- role_id: unique identifier for the role
- role_name: name of the role (ADMIN, LICENSED_PERSONA, PATIENT)
- permissions: list of permissions associated with the role
- description: description of the role

## Permission
- permission_id: unique identifier for the permission
- functionality: functionality associated with the permission (e.g. MY_PROFILE_DATA, MY_BLOODTESTS_DATA, STATISTICS_DATAd)
- permission_name: name of the permission (READ, WRITE, UPDATE, DELETE)
- description: description of the permission