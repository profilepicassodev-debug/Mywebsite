import 'package:flutter/foundation.dart';

class MemberDirectoryItem {
  MemberDirectoryItem({required this.id, required this.name, required this.status, required this.plan});
  final String id;
  final String name;
  final String status; // active, due, expired
  final String plan;
}

class MemberDirectoryProvider extends ChangeNotifier {
  final List<MemberDirectoryItem> _members = <MemberDirectoryItem>[
    MemberDirectoryItem(id: 'm1', name: 'Riya Sharma', status: 'active', plan: 'Premium'),
    MemberDirectoryItem(id: 'm2', name: 'Arjun Mehta', status: 'due', plan: 'Standard'),
    MemberDirectoryItem(id: 'm3', name: 'Zoya Khan', status: 'expired', plan: 'Standard'),
  ];

  List<MemberDirectoryItem> get members => List<MemberDirectoryItem>.unmodifiable(_members);

  List<MemberDirectoryItem> search({String q = '', String? status, String? plan}) {
    return _members.where((MemberDirectoryItem m) {
      final bool qOk = q.isEmpty || m.name.toLowerCase().contains(q.toLowerCase());
      final bool statusOk = status == null || status == 'all' || m.status == status;
      final bool planOk = plan == null || plan == 'all' || m.plan == plan;
      return qOk && statusOk && planOk;
    }).toList();
  }
}


