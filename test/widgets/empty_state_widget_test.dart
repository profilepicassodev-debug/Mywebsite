import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thexl_gym/core/widgets/empty_state_widget.dart';

void main() {
  group('EmptyStateWidget Tests', () {
    testWidgets('displays no data state correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyStateWidget.noData(
              title: 'No Members',
              message: 'No members found',
            ),
          ),
        ),
      );

      expect(find.text('No Members'), findsOneWidget);
      expect(find.text('No members found'), findsOneWidget);
      expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
    });

    testWidgets('displays error state with retry button', (WidgetTester tester) async {
      bool retryTapped = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyStateWidget.error(
              onAction: () => retryTapped = true,
            ),
          ),
        ),
      );

      expect(find.text('Something Went Wrong'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      
      await tester.tap(find.text('Retry'));
      await tester.pump();
      
      expect(retryTapped, true);
    });

    testWidgets('displays no results state', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EmptyStateWidget.noResults(
              searchQuery: 'John Doe',
            ),
          ),
        ),
      );

      expect(find.textContaining('No results for "John Doe"'), findsOneWidget);
      expect(find.byIcon(Icons.search_off), findsOneWidget);
    });

    testWidgets('displays access denied state', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyStateWidget(
              type: EmptyStateType.accessDenied,
            ),
          ),
        ),
      );

      expect(find.text('Access Denied'), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    });
  });
}

