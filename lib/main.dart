import 'package:flutter/material.dart';

void main() {
  runApp(const RemedialTrackerApp());
}

class RemedialTrackerApp extends StatelessWidget {
  const RemedialTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Remedial Progress Monitor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const TrackerHomePage(),
    );
  }
}

enum Audience { teacher, parent }

enum ExamPath { bece, wassce }

class Student {
  const Student({
    required this.id,
    required this.name,
    required this.examPath,
    required this.parentName,
    required this.guardianPhone,
    required this.subjectProgress,
    required this.remedialAttendance,
    required this.lastAssessment,
    required this.teacherComment,
  });

  final String id;
  final String name;
  final ExamPath examPath;
  final String parentName;
  final String guardianPhone;
  final Map<String, int> subjectProgress;
  final int remedialAttendance;
  final int lastAssessment;
  final String teacherComment;

  double get averageProgress =>
      subjectProgress.values.reduce((a, b) => a + b) / subjectProgress.length;

  String get examLabel => examPath == ExamPath.bece ? 'BECE' : 'WASSCE';
}

class TrackerHomePage extends StatefulWidget {
  const TrackerHomePage({super.key});

  @override
  State<TrackerHomePage> createState() => _TrackerHomePageState();
}

class _TrackerHomePageState extends State<TrackerHomePage> {
  Audience _audience = Audience.teacher;
  int _selectedTab = 0;

  final List<Student> _students = const [
    Student(
      id: 'S001',
      name: 'Ama Owusu',
      examPath: ExamPath.bece,
      parentName: 'Mrs. Adwoa Owusu',
      guardianPhone: '+233 24 111 1111',
      subjectProgress: {
        'Mathematics': 78,
        'English': 72,
        'Science': 74,
        'Social Studies': 68,
      },
      remedialAttendance: 92,
      lastAssessment: 75,
      teacherComment: 'Consistent growth. Needs vocabulary practice.',
    ),
    Student(
      id: 'S002',
      name: 'Kojo Mensah',
      examPath: ExamPath.wassce,
      parentName: 'Mr. Kwame Mensah',
      guardianPhone: '+233 20 222 2222',
      subjectProgress: {
        'Core Mathematics': 66,
        'English Language': 63,
        'Integrated Science': 59,
        'Social Studies': 61,
      },
      remedialAttendance: 84,
      lastAssessment: 62,
      teacherComment: 'Needs closer supervision on assignment deadlines.',
    ),
    Student(
      id: 'S003',
      name: 'Efua Boateng',
      examPath: ExamPath.bece,
      parentName: 'Mrs. Aba Boateng',
      guardianPhone: '+233 55 333 3333',
      subjectProgress: {
        'Mathematics': 88,
        'English': 81,
        'Science': 85,
        'Social Studies': 79,
      },
      remedialAttendance: 96,
      lastAssessment: 84,
      teacherComment: 'Excellent performance. Encourage timed revision drills.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardView(students: _students, audience: _audience),
      StudentsView(students: _students, audience: _audience),
      ReportsView(students: _students),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('BECE/WASSCE Remedial Tracker'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SegmentedButton<Audience>(
              segments: const [
                ButtonSegment(
                  value: Audience.teacher,
                  label: Text('Teacher'),
                  icon: Icon(Icons.school),
                ),
                ButtonSegment(
                  value: Audience.parent,
                  label: Text('Parent'),
                  icon: Icon(Icons.family_restroom),
                ),
              ],
              selected: {_audience},
              onSelectionChanged: (values) {
                setState(() {
                  _audience = values.first;
                });
              },
            ),
          ),
        ],
      ),
      body: pages[_selectedTab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) {
          setState(() {
            _selectedTab = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Overview'),
          NavigationDestination(icon: Icon(Icons.people), label: 'Students'),
          NavigationDestination(icon: Icon(Icons.analytics), label: 'Reports'),
        ],
      ),
    );
  }
}

class DashboardView extends StatelessWidget {
  const DashboardView({
    super.key,
    required this.students,
    required this.audience,
  });

  final List<Student> students;
  final Audience audience;

  @override
  Widget build(BuildContext context) {
    final beceCount = students.where((s) => s.examPath == ExamPath.bece).length;
    final wassceCount = students.length - beceCount;
    final avgAttendance = students
            .map((s) => s.remedialAttendance)
            .reduce((a, b) => a + b) /
        students.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _SummaryCard(
              title: 'Students in Remedials',
              value: '${students.length}',
              subtitle: '$beceCount BECE · $wassceCount WASSCE',
              icon: Icons.groups,
            ),
            _SummaryCard(
              title: 'Average Attendance',
              value: '${avgAttendance.toStringAsFixed(1)}%',
              subtitle: 'Across all remedial sessions',
              icon: Icons.event_available,
            ),
            _SummaryCard(
              title: 'Viewer',
              value: audience == Audience.teacher ? 'Teacher' : 'Parent',
              subtitle: 'Access-focused content enabled',
              icon: Icons.verified_user,
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Priority Learners',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        ...students
            .where((s) => s.averageProgress < 70 || s.remedialAttendance < 85)
            .map(
              (student) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(student.name.characters.first),
                  ),
                  title: Text('${student.name} (${student.examLabel})'),
                  subtitle: Text(
                    'Progress ${student.averageProgress.toStringAsFixed(1)}% · Attendance ${student.remedialAttendance}%',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                ),
              ),
            ),
      ],
    );
  }
}

class StudentsView extends StatelessWidget {
  const StudentsView({
    super.key,
    required this.students,
    required this.audience,
  });

  final List<Student> students;
  final Audience audience;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: students.length,
      padding: const EdgeInsets.all(16),
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final student = students[index];
        return Card(
          child: ExpansionTile(
            leading: CircleAvatar(child: Text(student.name.characters.first)),
            title: Text(student.name),
            subtitle: Text(
              '${student.examLabel} · Assessment ${student.lastAssessment}% · Attendance ${student.remedialAttendance}%',
            ),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Subject Progress',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 8),
              ...student.subjectProgress.entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _ProgressLine(subject: entry.key, value: entry.value),
                ),
              ),
              if (audience == Audience.teacher) ...[
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.comment),
                  title: const Text('Teacher Remark'),
                  subtitle: Text(student.teacherComment),
                ),
              ] else ...[
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.phone),
                  title: Text('Guardian: ${student.parentName}'),
                  subtitle: Text(student.guardianPhone),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class ReportsView extends StatelessWidget {
  const ReportsView({super.key, required this.students});

  final List<Student> students;

  @override
  Widget build(BuildContext context) {
    final ranked = [...students]
      ..sort((a, b) => b.averageProgress.compareTo(a.averageProgress));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Performance Ranking',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Card(
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Student')),
              DataColumn(label: Text('Exam')),
              DataColumn(label: Text('Progress')),
            ],
            rows: ranked
                .map(
                  (student) => DataRow(cells: [
                    DataCell(Text(student.name)),
                    DataCell(Text(student.examLabel)),
                    DataCell(Text('${student.averageProgress.toStringAsFixed(1)}%')),
                  ]),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'CSV export can be connected to your backend/API later.',
                ),
              ),
            );
          },
          icon: const Icon(Icons.download),
          label: const Text('Export Report'),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: Card(
        child: ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(subtitle),
          trailing: Text(
            value,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      ),
    );
  }
}

class _ProgressLine extends StatelessWidget {
  const _ProgressLine({required this.subject, required this.value});

  final String subject;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$subject - $value%'),
        const SizedBox(height: 4),
        LinearProgressIndicator(value: value / 100),
      ],
    );
  }
}
