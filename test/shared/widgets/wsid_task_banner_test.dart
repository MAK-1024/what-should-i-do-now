import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/app_theme.dart';
import 'package:wsidappp/shared/widgets/wsid_task_banner.dart';

void main() {
  Widget buildBanner(ThemeData theme) {
    return MaterialApp(
      theme: theme,
      home: Scaffold(
        body: Center(
          child: WsidTaskBanner(
            label: 'in progress',
            title: 'Write unit tests',
            subtitle: 'Work',
            actionLabel: 'Open',
            onAction: () {},
          ),
        ),
      ),
    );
  }

  testWidgets('uses exact Figma light theme colors', (tester) async {
    await tester.pumpWidget(buildBanner(buildLightTheme()));

    final container = tester.widget<Container>(find.byType(Container).first);
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.color, AppColors.warning50);
    expect(
      (decoration.border! as Border).top.color,
      AppColors.warning500,
    );

    final label = tester.widget<Text>(find.text('in progress'));
    expect(label.style?.color, AppColors.warning700);

    final title = tester.widget<Text>(find.text('Write unit tests'));
    expect(title.style?.color, AppColors.green900);

    final subtitle = tester.widget<Text>(find.text('Work'));
    expect(subtitle.style?.color, AppColors.grey600);

    final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
    expect(
      button.style?.foregroundColor?.resolve(<WidgetState>{}),
      AppColors.green500,
    );
    expect(
      button.style?.side?.resolve(<WidgetState>{})?.color,
      AppColors.green500,
    );
  });

  testWidgets('uses dark theme semantic colors', (tester) async {
    await tester.pumpWidget(buildBanner(buildDarkTheme()));

    final container = tester.widget<Container>(find.byType(Container).first);
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.color, AppColors.darkAccentContainer);
    expect(
      (decoration.border! as Border).top.color,
      AppColors.warning500,
    );

    final label = tester.widget<Text>(find.text('in progress'));
    expect(label.style?.color, AppColors.warning500);

    final title = tester.widget<Text>(find.text('Write unit tests'));
    expect(title.style?.color, AppColors.darkTextPrimary);

    final subtitle = tester.widget<Text>(find.text('Work'));
    expect(subtitle.style?.color, AppColors.darkTextSecondary);

    final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
    expect(
      button.style?.foregroundColor?.resolve(<WidgetState>{}),
      AppColors.primaryDark,
    );
    expect(
      button.style?.side?.resolve(<WidgetState>{})?.color,
      AppColors.primaryDark,
    );
  });
}
