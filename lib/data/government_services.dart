import 'package:duevia/models/government_service.dart';

final governmentServices = <GovernmentService>[
  GovernmentService(
    name: 'Aadhaar enrolment or update',
    category: 'Identity Documents',
    eligibility: 'For residents seeking Aadhaar enrolment or an update to their Aadhaar record.',
    documents: [
      'Proof of identity',
      'Proof of address',
      'Proof of date of birth, if required',
    ],
    steps: [
      'Check the current UIDAI requirements and locate an enrolment or update centre.',
      'Carry original supporting documents.',
      'Complete the resident form and provide biometrics if required.',
      'Receive acknowledgement and use the status-check facility where applicable.',
    ],
    website: Uri.parse('https://uidai.gov.in'),
  ),
  GovernmentService(
    name: 'Passport application or renewal',
    category: 'Identity Documents',
    eligibility:
        'For eligible Indian citizens applying for a passport or reissue.',
    documents: [
      'Identity and address documents',
      'Proof of date of birth',
      'Existing passport, for reissue',
    ],
    steps: [
      'Create or sign in to the Passport Seva account.',
      'Fill the application form and pay the applicable fee.',
      'Book an appointment at a Passport Seva Kendra.',
      'Visit the appointment with original documents.',
    ],
    website: Uri.parse('https://www.passportindia.gov.in'),
  ),
  GovernmentService(
    name: 'Birth or death certificate',
    category: 'Certificates',
    eligibility: 'For births or deaths recorded under the applicable local civil registration authority.',
    documents: [
      'Hospital or medical records, where applicable',
      'Identity and address proof',
      'Registration details',
    ],
    steps: [
      'Identify the jurisdiction in which the event was registered.',
      'Open the state or local civil-registration portal.',
      'Submit the application and supporting details.',
      'Track the application through the official portal.',
    ],
    website: Uri.parse('https://crsorgi.gov.in'),
  ),
  GovernmentService(
    name: 'PAN services',
    category: 'Tax',
    eligibility: 'For individuals or entities applying for or correcting a Permanent Account Number.',
    documents: ['Identity proof', 'Address proof', 'Date-of-birth proof'],
    steps: [
      'Choose the appropriate official PAN application or correction route.',
      'Complete the online form and upload or submit the required documents.',
      'Pay the applicable fee.',
      'Track acknowledgement and use the official status facility.',
    ],
    website: Uri.parse('https://www.incometax.gov.in'),
  ),
  GovernmentService(
    name: 'Income Tax filing',
    category: 'Tax',
    eligibility: 'For taxpayers required or eligible to file a return under applicable income-tax rules.',
    documents: [
      'PAN',
      'Aadhaar or applicable identity details',
      'Income statements and AIS or Form 26AS',
      'Deduction and investment records',
    ],
    steps: [
      'Sign in to the Income Tax Department e-filing portal.',
      'Choose the correct assessment year and return form.',
      'Review prefilled data and enter required information.',
      'Submit and complete electronic verification.',
    ],
    website: Uri.parse('https://www.incometax.gov.in'),
  ),
  GovernmentService(
    name: 'Digilocker document access',
    category: 'Certificates',
    eligibility: 'For users who have a DigiLocker account and need access to issued or uploaded records.',
    documents: [
      'Mobile number',
      'Aadhaar or other account verification details',
    ],
    steps: [
      'Sign in to DigiLocker.',
      'Choose an issuing department or upload a personal document.',
      'Verify the issued record through the official issuer.',
      'Access or share the document as permitted.',
    ],
    website: Uri.parse('https://www.digilocker.gov.in'),
  ),
  GovernmentService(
    name: 'National Scholarship Portal',
    category: 'Education',
    eligibility: 'For students eligible under a scheme published on the National Scholarship Portal.',
    documents: [
      'Student identity and admission details',
      'Bank account information',
      'Income or category certificates, if required',
    ],
    steps: [
      'Review live scheme eligibility on the portal.',
      'Register or sign in.',
      'Select an applicable scheme and complete the form.',
      'Upload required documents and track the application.',
    ],
    website: Uri.parse('https://scholarships.gov.in'),
  ),
  GovernmentService(
    name: 'Employment exchange registration',
    category: 'Employment',
    eligibility:
        'For job seekers eligible under their state employment-exchange rules.',
    documents: [
      'Identity and address proof',
      'Educational qualification certificates',
      'Experience certificates, if applicable',
    ],
    steps: [
      'Visit the official state or national employment portal.',
      'Create a job-seeker profile.',
      'Enter education and experience details.',
      'Upload supporting records and track opportunities.',
    ],
    website: Uri.parse('https://www.ncs.gov.in'),
  ),
  GovernmentService(
    name: 'Bank account and banking grievance',
    category: 'Banking',
    eligibility:
        'For bank customers needing account services or grievance escalation.',
    documents: [
      'Customer identification',
      'Account details',
      'Relevant transaction or complaint references',
    ],
    steps: [
      'Use the bank or RBI official portal.',
      'Submit the service request or complaint with transaction details.',
      'Use the bank grievance process before escalation.',
      'Track the complaint and escalate as permitted.',
    ],
    website: Uri.parse('https://cms.rbi.org.in'),
  ),
];
