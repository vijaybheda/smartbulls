import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smartbulls/app/theme/app_colors.dart';
import 'package:smartbulls/app/theme/app_spacing.dart';
import 'package:smartbulls/app/theme/app_typography.dart';

/// Builds light and dark [ThemeData] from the same function so they cannot drift.
///
/// Every Material 3 component theme and [ColorScheme] slot used by SmartBulls
/// is defined explicitly against [AppColors] tokens.
abstract final class AppTheme {
  static ThemeData light() => build(AppColors.light, Brightness.light);

  static ThemeData dark() => build(AppColors.dark, Brightness.dark);

  static ThemeData build(AppColors c, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final text = AppTypography.textTheme(c);
    final scheme = _colorScheme(c, brightness);
    final overlay = _systemOverlay(c, isDark: isDark);
    final outlineBorder = OutlineInputBorder(
      borderRadius: AppRadius.medium,
      borderSide: BorderSide(color: c.border),
    );
    const buttonShape = RoundedRectangleBorder(borderRadius: AppRadius.medium);
    const buttonPadding = EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.md,
    );
    const buttonMinSize = Size.fromHeight(48);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: AppTypography.sans,
      textTheme: text,
      primaryTextTheme: text.apply(
        bodyColor: c.onBrand,
        displayColor: c.onBrand,
      ),
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      cardColor: c.surface,
      dividerColor: c.border,
      disabledColor: c.textTertiary,
      hintColor: c.textTertiary,
      focusColor: c.brandMuted,
      hoverColor: c.brandMuted,
      highlightColor: c.brandMuted,
      splashColor: c.brandMuted,
      unselectedWidgetColor: c.textTertiary,
      secondaryHeaderColor: c.surfaceMuted,
      shadowColor: c.scrim,
      splashFactory:
          defaultTargetPlatform == TargetPlatform.iOS ||
              defaultTargetPlatform == TargetPlatform.macOS
          ? NoSplash.splashFactory
          : InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      applyElevationOverlayColor: isDark,
      extensions: <ThemeExtension<dynamic>>[c],

      // —— App chrome ——
      appBarTheme: AppBarTheme(
        backgroundColor: c.brandPrimaryDark,
        foregroundColor: c.onBrand,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: Colors.transparent,
        centerTitle: true,
        toolbarHeight: 56,
        titleSpacing: AppSpacing.lg,
        systemOverlayStyle: overlay,
        iconTheme: IconThemeData(
          color: c.onBrand,
          size: AppSpacing.iconSize,
        ),
        actionsIconTheme: IconThemeData(
          color: c.onBrand,
          size: AppSpacing.iconSize,
        ),
        titleTextStyle: text.titleMedium?.copyWith(
          color: c.onBrand,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
        toolbarTextStyle: text.bodyMedium?.copyWith(color: c.onBrand),
      ),
      bottomAppBarTheme: BottomAppBarThemeData(
        color: c.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        padding: AppSpacing.page,
        height: AppSpacing.bottomNavHeight,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.brandMuted,
        elevation: 0,
        height: AppSpacing.bottomNavHeight,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        overlayColor: WidgetStatePropertyAll(c.brandMuted),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelSmall?.copyWith(
            color: states.contains(WidgetState.selected)
                ? c.brandPrimary
                : c.textTertiary,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: AppSpacing.iconSize,
            color: states.contains(WidgetState.selected)
                ? c.brandPrimary
                : c.textTertiary,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: c.surface,
        elevation: 0,
        indicatorColor: c.brandMuted,
        selectedIconTheme: IconThemeData(
          color: c.brandPrimary,
          size: AppSpacing.iconSize,
        ),
        unselectedIconTheme: IconThemeData(
          color: c.textTertiary,
          size: AppSpacing.iconSize,
        ),
        selectedLabelTextStyle: text.labelMedium?.copyWith(
          color: c.brandPrimary,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: text.labelMedium?.copyWith(
          color: c.textTertiary,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: c.surface,
        selectedItemColor: c.brandPrimary,
        unselectedItemColor: c.textTertiary,
        selectedIconTheme: IconThemeData(
          color: c.brandPrimary,
          size: AppSpacing.iconSize,
        ),
        unselectedIconTheme: IconThemeData(
          color: c.textTertiary,
          size: AppSpacing.iconSize,
        ),
        selectedLabelStyle: text.labelSmall?.copyWith(
          color: c.brandPrimary,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: text.labelSmall?.copyWith(
          color: c.textTertiary,
        ),
        showSelectedLabels: true,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        landscapeLayout: BottomNavigationBarLandscapeLayout.centered,
      ),
      tabBarTheme: TabBarThemeData(
        indicatorColor: c.brandPrimary,
        indicatorSize: TabBarIndicatorSize.label,
        labelColor: c.brandPrimary,
        unselectedLabelColor: c.textTertiary,
        labelStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        unselectedLabelStyle: text.labelLarge,
        dividerColor: c.border,
        overlayColor: WidgetStatePropertyAll(c.brandMuted),
        splashFactory: InkSparkle.splashFactory,
      ),

      // —— Surfaces ——
      cardTheme: CardThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: c.scrim,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.large,
          side: BorderSide(color: c.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shadowColor: c.scrim,
        alignment: Alignment.center,
        insetPadding: AppSpacing.page,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.large),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyMedium?.copyWith(color: c.textSecondary),
        actionsPadding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        iconColor: c.brandPrimary,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        modalBackgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        modalElevation: 16,
        showDragHandle: true,
        dragHandleColor: c.border,
        dragHandleSize: const Size(40, AppSpacing.xs),
        clipBehavior: Clip.antiAlias,
        constraints: const BoxConstraints(maxWidth: 640),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrimColor: c.scrim,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(
            right: Radius.circular(AppRadius.lg),
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        shadowColor: c.scrim,
        position: PopupMenuPosition.under,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.medium,
          side: BorderSide(color: c.border),
        ),
        textStyle: text.bodyMedium,
        labelTextStyle: WidgetStatePropertyAll(text.bodyMedium),
        iconColor: c.textSecondary,
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(c.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shadowColor: WidgetStatePropertyAll(c.scrim),
          elevation: const WidgetStatePropertyAll(4),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: AppRadius.medium),
          ),
          padding: const WidgetStatePropertyAll(AppSpacing.cardCompact),
        ),
      ),
      menuBarTheme: MenuBarThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(c.surface),
          elevation: const WidgetStatePropertyAll(0),
        ),
      ),
      menuButtonTheme: MenuButtonThemeData(
        style: MenuItemButton.styleFrom(
          foregroundColor: c.textPrimary,
          disabledForegroundColor: c.textTertiary,
          textStyle: text.bodyMedium,
          iconColor: c.textSecondary,
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: text.bodyMedium,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: c.surface,
          border: outlineBorder,
          enabledBorder: outlineBorder,
          focusedBorder: outlineBorder.copyWith(
            borderSide: BorderSide(color: c.brandPrimary, width: 1.5),
          ),
        ),
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(c.surface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: AppRadius.medium),
          ),
        ),
      ),
      bannerTheme: MaterialBannerThemeData(
        backgroundColor: c.surfaceMuted,
        surfaceTintColor: Colors.transparent,
        contentTextStyle: text.bodyMedium,
        dividerColor: c.border,
        elevation: 0,
        padding: AppSpacing.card,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.inverseSurface,
        closeIconColor: c.onInverseSurface,
        elevation: 4,
        showCloseIcon: false,
        insetPadding: AppSpacing.page,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: c.onInverseSurface,
        ),
        actionTextColor: c.brandPrimaryLight,
        disabledActionTextColor: c.onInverseSurfaceMuted,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.medium),
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: AppDurations.medium,
        showDuration: AppDurations.slow,
        padding: AppSpacing.chipPadding,
        margin: AppSpacing.gapVerticalMd,
        decoration: BoxDecoration(
          color: c.inverseSurface,
          borderRadius: AppRadius.small,
        ),
        textStyle: text.bodySmall?.copyWith(color: c.onInverseSurface),
      ),

      // —— Inputs ——
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        isDense: false,
        isCollapsed: false,
        alignLabelWithHint: true,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        floatingLabelAlignment: FloatingLabelAlignment.start,
        contentPadding: AppSpacing.row,
        hintStyle: text.bodyMedium?.copyWith(color: c.textTertiary),
        labelStyle: text.bodyMedium?.copyWith(color: c.textSecondary),
        floatingLabelStyle: text.bodySmall?.copyWith(color: c.brandPrimary),
        helperStyle: text.bodySmall?.copyWith(color: c.textTertiary),
        errorStyle: text.bodySmall?.copyWith(color: c.loss),
        prefixIconColor: c.textSecondary,
        suffixIconColor: c.textSecondary,
        iconColor: c.textSecondary,
        border: outlineBorder,
        enabledBorder: outlineBorder,
        disabledBorder: outlineBorder.copyWith(
          borderSide: BorderSide(color: c.border.withValues(alpha: 0.5)),
        ),
        focusedBorder: outlineBorder.copyWith(
          borderSide: BorderSide(color: c.brandPrimary, width: 1.5),
        ),
        errorBorder: outlineBorder.copyWith(
          borderSide: BorderSide(color: c.loss),
        ),
        focusedErrorBorder: outlineBorder.copyWith(
          borderSide: BorderSide(color: c.loss, width: 1.5),
        ),
        constraints: const BoxConstraints(minHeight: 48),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.brandPrimary,
        selectionColor: c.brandMuted,
        selectionHandleColor: c.brandPrimary,
      ),
      searchBarTheme: SearchBarThemeData(
        backgroundColor: WidgetStatePropertyAll(c.surface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(0),
        shadowColor: const WidgetStatePropertyAll(Colors.transparent),
        overlayColor: WidgetStatePropertyAll(c.brandMuted),
        side: WidgetStatePropertyAll(BorderSide(color: c.border)),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: AppRadius.pillRadius),
        ),
        padding: const WidgetStatePropertyAll(AppSpacing.row),
        textStyle: WidgetStatePropertyAll(text.bodyMedium),
        hintStyle: WidgetStatePropertyAll(
          text.bodyMedium?.copyWith(color: c.textTertiary),
        ),
      ),
      searchViewTheme: SearchViewThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        dividerColor: c.border,
        headerTextStyle: text.titleMedium,
        headerHintStyle: text.bodyMedium?.copyWith(color: c.textTertiary),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.large),
      ),

      // —— Buttons ——
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.brandPrimary,
          foregroundColor: c.onBrand,
          disabledBackgroundColor: c.surfaceMuted,
          disabledForegroundColor: c.textTertiary,
          shadowColor: c.scrim,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          padding: buttonPadding,
          shape: buttonShape,
          minimumSize: buttonMinSize,
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.brandPrimary,
          foregroundColor: c.onBrand,
          disabledBackgroundColor: c.surfaceMuted,
          disabledForegroundColor: c.textTertiary,
          shadowColor: c.scrim,
          elevation: 1,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          padding: buttonPadding,
          shape: buttonShape,
          minimumSize: buttonMinSize,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.brandPrimaryDark,
          disabledForegroundColor: c.textTertiary,
          backgroundColor: Colors.transparent,
          side: BorderSide(color: c.brandPrimary),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          padding: buttonPadding,
          shape: buttonShape,
          minimumSize: buttonMinSize,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.brandPrimaryDark,
          disabledForegroundColor: c.textTertiary,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          padding: buttonPadding,
          shape: buttonShape,
          minimumSize: const Size(48, 40),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: c.textPrimary,
          disabledForegroundColor: c.textTertiary,
          hoverColor: c.brandMuted,
          highlightColor: c.brandMuted,
          minimumSize: const Size(48, 48),
          iconSize: AppSpacing.iconSize,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.medium),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: c.brandPrimary,
        foregroundColor: c.onBrand,
        focusColor: c.brandMuted,
        hoverColor: c.brandMuted,
        splashColor: c.brandMuted,
        elevation: 4,
        focusElevation: 6,
        hoverElevation: 6,
        highlightElevation: 8,
        disabledElevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.large),
        extendedPadding: AppSpacing.row,
        extendedTextStyle: text.labelLarge?.copyWith(
          color: c.onBrand,
          fontWeight: FontWeight.w700,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return c.brandPrimary;
            }
            return c.surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return c.onBrand;
            }
            return c.textSecondary;
          }),
          side: WidgetStatePropertyAll(BorderSide(color: c.border)),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: AppRadius.medium),
          ),
          textStyle: WidgetStatePropertyAll(text.labelMedium),
          padding: const WidgetStatePropertyAll(AppSpacing.chipPadding),
        ),
        selectedIcon: const SizedBox.shrink(),
      ),
      toggleButtonsTheme: ToggleButtonsThemeData(
        color: c.textSecondary,
        selectedColor: c.onBrand,
        disabledColor: c.textTertiary,
        fillColor: c.brandPrimary,
        focusColor: c.brandMuted,
        highlightColor: c.brandMuted,
        hoverColor: c.brandMuted,
        splashColor: c.brandMuted,
        borderColor: c.border,
        selectedBorderColor: c.brandPrimary,
        disabledBorderColor: c.border,
        borderRadius: AppRadius.medium,
        borderWidth: AppSpacing.hairline,
        constraints: const BoxConstraints(minHeight: 40, minWidth: 48),
        textStyle: text.labelMedium,
      ),

      // —— Selection controls ——
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return c.surfaceMuted;
          }
          if (states.contains(WidgetState.selected)) {
            return c.brandPrimary;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStatePropertyAll(c.onBrand),
        overlayColor: WidgetStatePropertyAll(c.brandMuted),
        side: BorderSide(color: c.textTertiary, width: 1.5),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.small),
        materialTapTargetSize: MaterialTapTargetSize.padded,
        visualDensity: VisualDensity.standard,
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return c.brandPrimary;
          }
          return c.textTertiary;
        }),
        overlayColor: WidgetStatePropertyAll(c.brandMuted),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return c.onBrand;
          }
          return c.surface;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return c.brandPrimary;
          }
          return c.surfaceMuted;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.transparent;
          }
          return c.border;
        }),
        overlayColor: WidgetStatePropertyAll(c.brandMuted),
        materialTapTargetSize: MaterialTapTargetSize.padded,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: c.brandPrimary,
        inactiveTrackColor: c.surfaceMuted,
        disabledActiveTrackColor: c.border,
        disabledInactiveTrackColor: c.surfaceMuted,
        activeTickMarkColor: c.onBrand,
        inactiveTickMarkColor: c.border,
        thumbColor: c.brandPrimary,
        disabledThumbColor: c.textTertiary,
        overlayColor: c.brandMuted,
        valueIndicatorColor: c.brandPrimaryDark,
        valueIndicatorTextStyle: text.labelSmall?.copyWith(color: c.onBrand),
        trackHeight: AppSpacing.xs,
        showValueIndicator: ShowValueIndicator.onlyForDiscrete,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.surfaceMuted,
        selectedColor: c.brandMuted,
        disabledColor: c.surfaceMuted.withValues(alpha: 0.5),
        deleteIconColor: c.textSecondary,
        labelStyle: text.labelMedium?.copyWith(color: c.textPrimary),
        secondaryLabelStyle: text.labelMedium?.copyWith(color: c.onBrand),
        padding: AppSpacing.chipPadding,
        labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillRadius),
        side: BorderSide(color: c.border),
        elevation: 0,
        pressElevation: 0,
        selectedShadowColor: Colors.transparent,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        brightness: brightness,
        checkmarkColor: c.brandPrimary,
        iconTheme: IconThemeData(
          color: c.textSecondary,
          size: AppSpacing.iconSizeSmall,
        ),
      ),
      // —— Feedback & progress ——
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.brandPrimary,
        linearTrackColor: c.surfaceMuted,
        circularTrackColor: c.surfaceMuted,
        refreshBackgroundColor: c.surface,
        linearMinHeight: AppSpacing.xs,
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: c.loss,
        textColor: c.onBrand,
        smallSize: AppSpacing.sm,
        largeSize: AppSpacing.lg,
        alignment: AlignmentDirectional.topEnd,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        textStyle: text.labelSmall?.copyWith(
          color: c.onBrand,
          fontWeight: FontWeight.w700,
        ),
      ),

      // —— Lists & text ——
      listTileTheme: ListTileThemeData(
        iconColor: c.textSecondary,
        textColor: c.textPrimary,
        titleTextStyle: text.titleSmall,
        subtitleTextStyle: text.bodySmall?.copyWith(color: c.textSecondary),
        leadingAndTrailingTextStyle: text.labelMedium,
        contentPadding: AppSpacing.page,
        horizontalTitleGap: AppSpacing.md,
        minVerticalPadding: AppSpacing.sm,
        minLeadingWidth: AppSpacing.xxxl,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.medium),
        selectedColor: c.brandPrimary,
        selectedTileColor: c.brandMuted,
        tileColor: Colors.transparent,
        enableFeedback: true,
        dense: false,
        visualDensity: VisualDensity.standard,
      ),
      expansionTileTheme: ExpansionTileThemeData(
        backgroundColor: c.surface,
        collapsedBackgroundColor: c.surface,
        textColor: c.textPrimary,
        collapsedTextColor: c.textPrimary,
        iconColor: c.brandPrimary,
        collapsedIconColor: c.textSecondary,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.medium),
        collapsedShape:
            const RoundedRectangleBorder(borderRadius: AppRadius.medium),
        tilePadding: AppSpacing.page,
        childrenPadding: AppSpacing.card,
      ),
      dividerTheme: DividerThemeData(
        color: c.border,
        thickness: AppSpacing.hairline,
        space: AppSpacing.lg,
        indent: 0,
        endIndent: 0,
      ),
      iconTheme: IconThemeData(
        color: c.textPrimary,
        size: AppSpacing.iconSize,
        opacity: 1,
      ),
      primaryIconTheme: IconThemeData(
        color: c.onBrand,
        size: AppSpacing.iconSize,
      ),

      // —— Data display ——
      dataTableTheme: DataTableThemeData(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: AppRadius.large,
          border: Border.all(color: c.border),
        ),
        dataTextStyle: text.bodyMedium,
        headingTextStyle: text.labelLarge?.copyWith(
          color: c.textSecondary,
          fontWeight: FontWeight.w700,
        ),
        dataRowColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return c.brandMuted;
          }
          return c.surface;
        }),
        headingRowColor: WidgetStatePropertyAll(c.surfaceMuted),
        dividerThickness: AppSpacing.hairline,
        horizontalMargin: AppSpacing.lg,
        columnSpacing: AppSpacing.xl,
        checkboxHorizontalMargin: AppSpacing.md,
      ),

      // —— Overlays / pages ——
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(c.textTertiary),
        trackColor: WidgetStatePropertyAll(c.surfaceMuted),
        radius: const Radius.circular(AppRadius.pill),
        thickness: const WidgetStatePropertyAll(AppSpacing.xs),
        interactive: true,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: c.brandPrimaryDark,
        headerForegroundColor: c.onBrand,
        dayForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return c.textTertiary;
          }
          if (states.contains(WidgetState.selected)) {
            return c.onBrand;
          }
          return c.textPrimary;
        }),
        dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return c.brandPrimary;
          }
          return Colors.transparent;
        }),
        todayForegroundColor: WidgetStatePropertyAll(c.brandPrimary),
        todayBackgroundColor: const WidgetStatePropertyAll(Colors.transparent),
        todayBorder: BorderSide(color: c.brandPrimary),
        yearForegroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return c.onBrand;
          }
          return c.textPrimary;
        }),
        yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return c.brandPrimary;
          }
          return Colors.transparent;
        }),
        rangeSelectionBackgroundColor: c.brandMuted,
        dividerColor: c.border,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.large),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: c.surface,
        hourMinuteColor: c.surfaceMuted,
        hourMinuteTextColor: c.textPrimary,
        dayPeriodColor: c.brandMuted,
        dayPeriodTextColor: c.brandPrimaryDark,
        dialHandColor: c.brandPrimary,
        dialBackgroundColor: c.surfaceMuted,
        dialTextColor: c.textPrimary,
        entryModeIconColor: c.textSecondary,
        helpTextStyle: text.labelMedium,
        hourMinuteTextStyle: text.headlineMedium,
        dayPeriodTextStyle: text.labelLarge,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.large),
      ),

      // —— Misc ——
      typography: Typography.material2021(),
    );
  }

  static ColorScheme _colorScheme(AppColors c, Brightness brightness) {
    return ColorScheme(
      brightness: brightness,
      primary: c.brandPrimary,
      onPrimary: c.onBrand,
      primaryContainer: c.brandMuted,
      onPrimaryContainer: c.brandPrimaryDark,
      secondary: c.brandPrimaryDark,
      onSecondary: c.onBrand,
      secondaryContainer: c.surfaceMuted,
      onSecondaryContainer: c.brandPrimaryDark,
      tertiary: c.segmentEquity,
      onTertiary: c.onBrand,
      tertiaryContainer: c.surfaceMuted,
      onTertiaryContainer: c.segmentEquity,
      error: c.loss,
      onError: c.onBrand,
      errorContainer: c.flashLoss,
      onErrorContainer: c.loss,
      surface: c.surface,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      surfaceDim: c.groupedBackground,
      surfaceBright: c.surface,
      surfaceContainerLowest: c.background,
      surfaceContainerLow: c.groupedBackground,
      surfaceContainer: c.surface,
      surfaceContainerHigh: c.surfaceMuted,
      surfaceContainerHighest: c.surfaceMuted,
      outline: c.border,
      outlineVariant: c.border.withValues(alpha: 0.6),
      shadow: c.scrim,
      scrim: c.scrim,
      inverseSurface: c.inverseSurface,
      onInverseSurface: c.onInverseSurface,
      inversePrimary: c.brandPrimaryLight,
      surfaceTint: c.brandPrimary,
    );
  }

  static SystemUiOverlayStyle _systemOverlay(
    AppColors c, {
    required bool isDark,
  }) {
    final base = isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
    return base.copyWith(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: c.surface,
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
      systemNavigationBarDividerColor: c.border,
    );
  }
}
