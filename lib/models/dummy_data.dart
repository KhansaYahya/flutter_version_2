// lib/models/dummy_data.dart

class QuizModel {
  final String id;
  final String title;
  final String type;
  final String status;
  final String date;
  final int questionCount;
  final List<QuestionModel> questions;
  QuizModel({required this.id,required this.title,required this.type,required this.status,required this.date,required this.questionCount,required this.questions});
}

class QuestionModel {
  final String id;
  final String questionText;
  final String type;
  final List<String> options;
  final int correctOption;
  QuestionModel({required this.id,required this.questionText,required this.type,required this.options,required this.correctOption});
}

class ExitTicketQuestion {
  String prompt;
  String type;
  List<String> choices;

  ExitTicketQuestion({
    required this.prompt,
    this.type = 'Short Text',
    this.choices = const [],
  });

  List<String>? get options => choices.isNotEmpty ? choices : null;

  ExitTicketQuestion copyWith({
    String? prompt,
    String? type,
    List<String>? choices,
    List<String>? options,
  }) {
    return ExitTicketQuestion(
      prompt: prompt ?? this.prompt,
      type: type ?? this.type,
      choices: options ?? choices ?? this.choices,
    );
  }
}

class ExitTicketModel {
  final String id;
  final String title;
  final String status;
  final String joinCode;
  final List<ExitTicketQuestion> questions;
  final int responses;
  final int attendance;
  final bool trackAttendance;
  final String date;
  ExitTicketModel({required this.id,required this.title,required this.status,required this.joinCode,required this.questions,this.responses=0,this.attendance=0,this.trackAttendance=true,required this.date});
}

// ── Live Chat Models ───────────────────────────────────────────────────────

class LiveChatMessage {
  final String sender;
  final String msg;
  final String time;
  final bool isMine;

  const LiveChatMessage({
    required this.sender,
    required this.msg,
    required this.time,
    required this.isMine,
  });
}

class LiveChatSession {
  final String title;
  final String time;
  final int participants;
  final String? code; // only active chats have a code

  const LiveChatSession({
    required this.title,
    required this.time,
    required this.participants,
    this.code,
  });

  LiveChatSession copyWith({
    String? title,
    String? time,
    int? participants,
    String? code,
  }) {
    return LiveChatSession(
      title: title ?? this.title,
      time: time ?? this.time,
      participants: participants ?? this.participants,
      code: code ?? this.code,
    );
  }
}

// ── DummyData ──────────────────────────────────────────────────────────────

class DummyData {
  static List<QuizModel> quizzes = [
    QuizModel(id:'1',title:'Introduction to Biology',type:'Multiple Choice',status:'Ready',date:'Apr 10, 2026',questionCount:5,questions:[
      QuestionModel(id:'q1',questionText:'What is the powerhouse of the cell?',type:'mcq',options:['Nucleus','Mitochondria','Ribosome','Golgi Body'],correctOption:1),
      QuestionModel(id:'q2',questionText:'DNA stands for?',type:'mcq',options:['Deoxyribonucleic Acid','Dinitrogen Acid','Dynamic Nuclear Acid','None'],correctOption:0),
    ]),
    QuizModel(id:'2',title:'Mathematics Quiz',type:'Multiple Choice',status:'Ready',date:'Apr 8, 2026',questionCount:4,questions:[
      QuestionModel(id:'q1',questionText:'What is 2+2?',type:'mcq',options:['3','4','5','6'],correctOption:1),
    ]),
    QuizModel(id:'3',title:'True/False: History',type:'True/False',status:'Finished',date:'Apr 5, 2026',questionCount:6,questions:[
      QuestionModel(id:'q1',questionText:'Pakistan gained independence in 1947.',type:'truefalse',options:['True','False'],correctOption:0),
    ]),
    QuizModel(id:'4',title:'English Grammar',type:'Short Answer',status:'Ready',date:'Apr 3, 2026',questionCount:3,questions:[
      QuestionModel(id:'q1',questionText:'What is a noun?',type:'short',options:[],correctOption:-1),
    ]),
    QuizModel(id:'5',title:'Physics Concepts',type:'Multiple Choice',status:'Active',date:'Apr 12, 2026',questionCount:7,questions:[]),
  ];

  static List<ExitTicketModel> exitTickets = [
    ExitTicketModel(id:'et1',title:'End of Class Feedback',status:'Ended',joinCode:'AB12CD',responses:18,attendance:22,trackAttendance:true,date:'Apr 20, 2026',questions:[
      ExitTicketQuestion(prompt:"How confident are you about today's topic?",type:'Short Text'),
      ExitTicketQuestion(prompt:'What was the most confusing part?',type:'Short Text'),
    ]),
    ExitTicketModel(id:'et2',title:'Biology Session Check',status:'Ended',joinCode:'XY78ZQ',responses:25,attendance:28,trackAttendance:true,date:'Apr 18, 2026',questions:[
      ExitTicketQuestion(prompt:"Was today's lecture clear?",type:'True / False'),
      ExitTicketQuestion(prompt:'Rate your understanding',type:'Likert Scale'),
    ]),
  ];

  static List<Map<String, dynamic>> recentActivity = [
    {'title':'Biology Quiz launched','subtitle':'Instant Feedback mode • 12 students joined','time':'2 hours ago','icon':'quiz'},
    {'title':'Exit Ticket submitted','subtitle':'18 responses received','time':'5 hours ago','icon':'exit'},
    {'title':'Space Race completed','subtitle':'Blue team won • 24 participants','time':'Yesterday','icon':'race'},
    {'title':'Mathematics Quiz launched','subtitle':'Open Navigation mode • 8 students','time':'Yesterday','icon':'quiz'},
    {'title':'Live Chat session ended','subtitle':'34 messages exchanged','time':'2 days ago','icon':'chat'},
  ];

  static List<Map<String, dynamic>> reportData = [
    {'quiz':'Introduction to Biology','students':22,'avgScore':78,'completed':20,'date':'Apr 10, 2026'},
    {'quiz':'Mathematics Quiz','students':18,'avgScore':85,'completed':18,'date':'Apr 8, 2026'},
    {'quiz':'True/False: History','students':25,'avgScore':92,'completed':23,'date':'Apr 5, 2026'},
    {'quiz':'English Grammar','students':15,'avgScore':70,'completed':14,'date':'Apr 3, 2026'},
  ];

  // ── Live Chat dummy data ─────────────────────────────────────────────

  static List<LiveChatSession> initialActiveChats = const [
    LiveChatSession(
      title: 'Biology Q&A',
      time: 'Started 10:00 AM',
      participants: 18,
      code: 'BIO123',
    ),
  ];

  static List<LiveChatSession> initialPastChats = const [
    LiveChatSession(title: 'Chemistry Doubts', time: 'Yesterday',  participants: 12),
    LiveChatSession(title: 'Physics Review',   time: '2 days ago', participants: 9),
  ];

  static List<LiveChatMessage> dummyChatMessages = const [
    LiveChatMessage(sender: 'Student A', msg: 'Can you explain cell division again?', time: '10:01 AM', isMine: false),
    LiveChatMessage(sender: 'Student B', msg: 'When is the assignment due?',           time: '10:02 AM', isMine: false),
    LiveChatMessage(sender: 'You',       msg: 'Assignment is due Friday midnight.',     time: '10:03 AM', isMine: true),
    LiveChatMessage(sender: 'Student C', msg: 'Will there be a quiz next week?',       time: '10:05 AM', isMine: false),
    LiveChatMessage(sender: 'You',       msg: 'Yes, covering chapters 3 and 4.',       time: '10:06 AM', isMine: true),
    LiveChatMessage(sender: 'Student D', msg: 'Can we get extra practice problems?',   time: '10:08 AM', isMine: false),
  ];
}