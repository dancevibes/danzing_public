import 'package:dan_z_i_n_g/calendar/calendar/calendar_widget.dart';
import 'package:dan_z_i_n_g/calendar/pdf_schedule/pdf_schedule_import_widget.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const SessionWidgetPreviewApp());
}

class SessionWidgetPreviewApp extends StatelessWidget {
  const SessionWidgetPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1800AD),
      ),
      home: const SessionPreviewScreen(),
    );
  }
}

class SessionPreviewScreen extends StatelessWidget {
  const SessionPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Session widget previews'),
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PreviewSectionTitle('Calendar widget'),
              SizedBox(height: 12),
              SizedBox(
                height: 760,
                child: CalendarWidget(),
              ),
              SizedBox(height: 24),
              PreviewSectionTitle('PDF schedule import widget'),
              SizedBox(height: 12),
              SizedBox(
                height: 760,
                child: PdfScheduleImportWidget(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PreviewSectionTitle extends StatelessWidget {
  const PreviewSectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
