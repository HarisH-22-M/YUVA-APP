import 'package:flutter/material.dart';
import 'api_service.dart';

class FundsPage extends StatefulWidget {
  final String apiBaseUrl;
  const FundsPage({super.key, required this.apiBaseUrl});

  @override
  State<FundsPage> createState() => _FundsPageState();
}

class _FundsPageState extends State<FundsPage> {
  late final CommunityApiService _api = CommunityApiService(baseUrl: widget.apiBaseUrl);
  late Future<List<Map<String, dynamic>>> _future;

  // Fallback guidance content if API returns empty
  static const List<Map<String, dynamic>> _fallbackItems = [
    {
      'title': 'TN Startup Funding — Getting Started',
      'description':
          'If current calls are closed, prepare core documents and register on StartupTN to be ready for the next cohort. Keep pitch, traction, and incubator tie-ups handy to accelerate screening when windows open.', // general guidance
      'documents_needed': [
        'Founder ID and address proof (Aadhaar/PAN/Passport)', // docs in TN TANSEED guideline
        'Entity registration (Private Ltd/LLP/Partnership) certificate',
        'DPIIT recognition and StartupTN registration IDs',
        'Pitch deck (problem, solution, market, model, team, ask)',
        'Incubator MoU/acceptance letter (if available)',
        'Company bank passbook/cancelled cheque',
        'Founders’ PAN, company PAN, GST (if applicable)',
        'Basic financials or projections and fund utilization plan',
      ],
      'how_to_apply':
          'Create StartupTN profile, complete DPIIT recognition, shortlist an incubator, and apply during TANSEED windows via the portal. Prepare a 2-minute product video and a concise pitch deck as per shortlisting criteria.', // process & video/pitch pointers
      'start_date': '',
      'end_date': '',
      'source_url': 'https://startuptn.in',
    },
    {
      'title': 'TANSEED overview and readiness checklist',
      'description':
          'TANSEED supports early-stage TN startups with grant support focused on prototype/product readiness, with priority for innovation and potential job creation. Calls open in cycles; prepare early to avoid rush.', // summary
      'documents_needed': [
        'Founders’ KYC and company KYC',
        'Incubator details (if incubated ≥6 months preferred)',
        'Video demo link and product screenshots',
        'Cap table showing ≥51% Indian promoter holding',
        'No-dues/blacklist self-declaration for government agencies',
        'Utilization milestones for tranche release',
        'Signed agreements and stamp paper (post-sanction)',
      ],
      'how_to_apply':
          'Monitor StartupTN announcements and apply on the portal; selection considers innovation, team pedigree, problem depth, PMF signals, and clear deliverables in the fund-usage plan.', // shortlisting criteria
      'start_date': '',
      'end_date': '',
      'source_url': 'https://startuptn.in',
    },
  ];

  @override
  void initState() {
    super.initState();
    _future = _api.fetchTnFunds();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('TN Startup Funds')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final fetched = snapshot.data ?? const [];
          final items = fetched.isEmpty ? _fallbackItems : fetched;

          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, i) {
              final m = items[i];
              final title = (m['title'] as String?) ?? 'TN Startup Scheme';
              final description = (m['description'] as String?) ?? '';
              final docs = (m['documents_needed'] as List?)?.cast<String>() ?? const <String>[];
              final apply = (m['how_to_apply'] as String?) ?? '';
              final start = (m['start_date'] as String?) ?? '';
              final end = (m['end_date'] as String?) ?? '';
              final source = (m['source_url'] as String?) ?? '';

              return Card(
                margin: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      if (description.isNotEmpty)
                        Text(description, style: const TextStyle(color: Colors.black87)),
                      const SizedBox(height: 8),
                      if (docs.isNotEmpty) ...[
                        const Text('Documents Needed:', style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        for (final d in docs.take(8)) Text('• $d'),
                        if (docs.length > 8) Text('• +${docs.length - 8} more'),
                        const SizedBox(height: 8),
                      ],
                      Row(
                        children: [
                          if (start.isNotEmpty) Text('Start: $start'),
                          if (start.isNotEmpty && end.isNotEmpty) const SizedBox(width: 12),
                          if (end.isNotEmpty) Text('End: $end'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          if (apply.isNotEmpty)
                            TextButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Apply: $apply')),
                                );
                              },
                              child: const Text('Apply'),
                            ),
                          if (source.isNotEmpty)
                            TextButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Source: $source')),
                                );
                              },
                              child: const Text('Source'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
