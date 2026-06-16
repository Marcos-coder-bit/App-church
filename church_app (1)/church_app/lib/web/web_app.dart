// lib/web/web_app.dart
// ═════════════════════════════════════════════════════════════════════════════
// CONFIGURAÇÃO ESPECÍFICA PARA WEB
//
// Este arquivo contém configurações e widgets específicos para a versão web
// do app. Inclui responsividade, layout desktop e gerenciamento de tela.
// ═════════════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

/// Configuração de temas para web
class WebAppConfig {
  /// Breakpoints responsivos para web
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1200;
  static const double desktopBreakpoint = 1920;

  /// Cores do tema web
  static const Color primaryColor = Color(0xFF6B4CE6);
  static const Color secondaryColor = Color(0xFF4CAF50);
  static const Color backgroundColor = Color(0xFFF5F5F5);
  static const Color errorColor = Color(0xFFE53935);

  /// Padding padrão por tamanho de tela
  static double getPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < mobileBreakpoint) return 16.0;
    if (width < tabletBreakpoint) return 24.0;
    return 32.0;
  }

  /// Tamanho máximo de conteúdo
  static double getMaxWidth(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < mobileBreakpoint) return width;
    if (width < tabletBreakpoint) return 1000;
    return 1400;
  }

  /// Columns para grid responsivo
  static int getGridColumns(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < mobileBreakpoint) return 1;
    if (width < tabletBreakpoint) return 2;
    return 3;
  }
}

/// Mixin para widgets responsivos
mixin ResponsiveWidgetMixin on Widget {
  bool get isMobile => ResponsiveBreakpoints.of(context!).isMobile;
  bool get isTablet => ResponsiveBreakpoints.of(context!).isTablet;
  bool get isDesktop => ResponsiveBreakpoints.of(context!).isDesktop;
}

/// Layout wrapper para conteúdo web responsivo
class WebLayout extends StatelessWidget {
  final Widget child;
  final bool showSidebar;
  final Widget? sidebar;
  final Widget? appBar;
  final Widget? floatingButton;

  const WebLayout({
    Key? key,
    required this.child,
    this.showSidebar = false,
    this.sidebar,
    this.appBar,
    this.floatingButton,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar as PreferredSizeWidget?,
      body: ResponsiveRowColumn(
        layout: ResponsiveRowColumnType.ROW,
        children: [
          // Sidebar (apenas em desktop)
          if (showSidebar && !MediaQuery.of(context).size.width.toInt() < 1200)
            ResponsiveRowColumnItem(
              rowFlex: 0,
              child: Container(
                width: 250,
                color: Colors.grey[100],
                child: sidebar ?? const SizedBox.shrink(),
              ),
            ),

          // Conteúdo principal
          ResponsiveRowColumnItem(
            rowFlex: 1,
            child: Container(
              constraints: BoxConstraints(
                maxWidth: WebAppConfig.getMaxWidth(context),
              ),
              padding: EdgeInsets.all(WebAppConfig.getPadding(context)),
              child: child,
            ),
          ),
        ],
      ),
      floatingActionButton: floatingButton,
    );
  }
}

/// Navbar para web
class WebAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;

  const WebAppBar({
    Key? key,
    required this.title,
    this.actions,
    this.leading,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      leading: leading,
      actions: actions,
      backgroundColor: Colors.white,
      elevation: 2,
      shadowColor: Colors.black12,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// Grid responsivo para web
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final int crossAxisCount;
  final double spacing;
  final bool autoSpacing;

  const ResponsiveGrid({
    Key? key,
    required this.children,
    this.crossAxisCount = 1,
    this.spacing = 16,
    this.autoSpacing = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final columns =
        autoSpacing ? WebAppConfig.getGridColumns(context) : crossAxisCount;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
      ),
      itemCount: children.length,
      itemBuilder: (context, index) => children[index],
    );
  }
}

/// Card responsivo para web
class ResponsiveCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final double? elevation;
  final VoidCallback? onTap;

  const ResponsiveCard({
    Key? key,
    required this.child,
    this.padding,
    this.elevation,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: elevation ?? 2,
        child: Padding(
          padding: padding ?? const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }
}
