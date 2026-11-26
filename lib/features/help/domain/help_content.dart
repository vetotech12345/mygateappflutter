/// Frequently asked questions shown in Help & Support. Keep answers in step
/// with the app: each one names the screen that does the job.
const helpTopics = <(String, List<(String, String)>)>[
  (
    'Visitors and the gate',
    [
      (
        'How do I approve a visitor at the gate?',
        'When security registers a visitor for your flat you get a notification. Open it, or look under '
            '"Waiting for you" on Home, and tap Approve or Reject. Security sees your answer right away.',
      ),
      (
        'How do I invite a guest in advance?',
        'Use Invite Visitor. You get a 6-digit code to share. The guest shows it at the gate and security lets '
            'them in without calling you.',
      ),
      (
        'How do I book a plumber or an electrician?',
        'All services → Service Visit → Book a visit. Share the code with them. Security records when they come '
            'in and when they leave.',
      ),
      (
        'What is a gate pass?',
        'When furniture, appliances or boxes leave your flat (shifting, repair, sale), create a gate pass and '
            'share its code with the person carrying them. Security checks the items and lets them out once.',
      ),
    ],
  ),
  (
    'Safety',
    [
      (
        'When should I use SOS?',
        'Only in a real emergency: a medical problem, fire, a security threat or someone stuck in a lift. '
            'Security at every gate is alerted, and so is everyone in My Family with a phone number. '
            'You can cancel the alert if it was a mistake.',
      ),
      (
        'How does the Kid Exit Pass work?',
        'Add your child in My Family and mark them as under 18. Then create a pass for the time they may go out. '
            'Security lets them leave only with a valid pass, and you are told when they leave and when they are back.',
      ),
    ],
  ),
  (
    'Family and account',
    [
      (
        'How do I give a family member their own login?',
        'Open My Family, tap the member and turn on App access. They sign in with their own mobile number and get '
            'your flat\'s visitor requests and alerts.',
      ),
      (
        'Why am I not getting notifications?',
        'Check Profile → Notification settings, and allow notifications for SafeGate in your phone\'s settings. '
            'Visitor approvals and emergency alerts are always on.',
      ),
      (
        'Who can see my phone number?',
        'Security and the society office. Other residents see it in the Directory only if you turn on '
            '"Show my number to neighbours".',
      ),
    ],
  ),
  (
    'Community',
    [
      (
        'Who can create polls and events?',
        'Any resident. Everyone in the society is told about a new poll or event, and you can vote or reply '
            'from the app.',
      ),
      (
        'How do I report a problem in the society?',
        'Use Complaints for things like leaks, lifts or cleaning. The society office updates you there until '
            'it is fixed.',
      ),
    ],
  ),
];

/// Shortest and longest app feedback.
const feedbackMinLength = 10;
const feedbackMaxLength = 1000;

/// Sends feedback about the app to the SafeGate team (`POST /feedback`).
abstract interface class FeedbackRepository {
  Future<void> send(String message);
}
