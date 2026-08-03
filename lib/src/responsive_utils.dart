import 'package:flutter/material.dart';

/// Responsive utilities for card-based mobile games
/// Uses iPhone 16 (393x852) as the baseline reference design
///
/// Built for Sultan's Gambit and generalized for card game developers
class ResponsiveUtils {
  // iPhone 16 dimensions as baseline
  static const double _referenceWidth = 393.0;
  static const double _referenceHeight = 852.0;
  
  /// Get scale factor based on screen width (primary scaling method)
  static double getScaleFactor(BuildContext context) {
    final size = MediaQuery.of(context).size;
    // Scale based on width, constrained to reasonable bounds
    final scale = (size.width / _referenceWidth).clamp(0.8, 1.2);
    return scale;
  }
  
  /// Get scale factor specifically for height-based elements
  static double getHeightScaleFactor(BuildContext context) {
    final size = MediaQuery.of(context).size;
    // For height scaling, use a more conservative approach
    final scale = (size.height / _referenceHeight).clamp(0.85, 1.15);
    return scale;
  }
  
  /// Scale width values proportionally
  static double scaleWidth(BuildContext context, double width) {
    return width * getScaleFactor(context);
  }
  
  /// Scale height values proportionally  
  static double scaleHeight(BuildContext context, double height) {
    return height * getHeightScaleFactor(context);
  }
  
  /// Scale font sizes proportionally
  static double scaleFont(BuildContext context, double fontSize) {
    return fontSize * getScaleFactor(context);
  }
  
  /// Scale padding/margin values
  static EdgeInsets scalePadding(BuildContext context, EdgeInsets padding) {
    final scale = getScaleFactor(context);
    return EdgeInsets.only(
      left: padding.left * scale,
      top: padding.top * scale,
      right: padding.right * scale,
      bottom: padding.bottom * scale,
    );
  }
  
  /// Get device category for conditional logic
  static DeviceSize getDeviceSize(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    // Updated to use height-based categorization for better game layout relevance:
    // iPhone SE: 667px height (compact)
    // iPhone 11 Pro: 812px, iPhone 16: 852px, iPhone 11: 896px (standard)
    // iPhone Pro Max models: 920px+ (large)
    if (height <= 750) return DeviceSize.compact;    // iPhone SE and similar small devices
    if (height <= 920) return DeviceSize.standard;   // iPhone 11 Pro, iPhone 11, iPhone 16, most phones
    return DeviceSize.large;                         // iPhone Pro Max models (920px+)
  }
  
  /// Check if current device is the baseline (iPhone 16 size)
  static bool isBaselineDevice(BuildContext context) {
    final size = MediaQuery.of(context).size;
    // iPhone 16: 393x852 - focus on height since that's our primary categorization factor
    return (size.height >= 840 && size.height <= 860) && 
           (size.width >= 390 && size.width <= 400);
  }
  
  // === CARD DIMENSION SYSTEM ===
  // Standard card aspect ratio: 2:3 (width:height)
  static const double _cardAspectRatio = 2.0 / 3.0;
  
  /// Get standardized card dimensions for ALL cards (hand, battlefield, etc.)
  /// This ensures visual consistency across the entire game
  static CardDimensions getBattlefieldCardDimensions(BuildContext context) {
    final deviceSize = getDeviceSize(context);
    
    // Base card widths per device type (maintaining 2:3 aspect ratio)
    double baseWidth;
    switch (deviceSize) {
      case DeviceSize.compact:
        baseWidth = 58.0; // Smaller for compact devices
        break;
      case DeviceSize.standard:
        baseWidth = 65.0; // Standard size (iPhone 16 baseline)
        break;
      case DeviceSize.large:
        baseWidth = 70.0; // Slightly larger for big phones
        break;
    }
    
    final scaledWidth = scaleWidth(context, baseWidth);
    final scaledHeight = scaledWidth / _cardAspectRatio;
    
    return CardDimensions(width: scaledWidth, height: scaledHeight);
  }
  
  /// Get dimensions for full-size cards (like in dialogs, collection view)
  static CardDimensions getFullCardDimensions(BuildContext context) {
    final deviceSize = getDeviceSize(context);
    
    // Full card dimensions (original CardWidget sizes)
    double baseWidth;
    switch (deviceSize) {
      case DeviceSize.compact:
        baseWidth = 110.0; // Reduced for compact
        break;
      case DeviceSize.standard:
        baseWidth = 120.0; // Original size for iPhone 16
        break;
      case DeviceSize.large:
        baseWidth = 130.0; // Enhanced for large phones
        break;
    }
    
    final scaledWidth = scaleWidth(context, baseWidth);
    final scaledHeight = scaledWidth / _cardAspectRatio; // Maintain 2:3 ratio
    
    return CardDimensions(width: scaledWidth, height: scaledHeight);
  }
  
  // === DECK BUILDER RESPONSIVE SYSTEM ===
  
  /// Get guaranteed deck area height that ensures both rows are always visible
  static double getDeckAreaHeight(BuildContext context) {
    final cardDims = getBattlefieldCardDimensions(context);
    final deviceSize = getDeviceSize(context);
    
    // Calculate minimum height needed for 2 rows + spacing + padding
    final cardHeight = cardDims.height;
    final gridSpacing = getDeckGridSpacing(context); // 0.5
    final gridPadding = getDeckGridPadding(context); // 1.0
    
    // Base calculation: 2 card rows + 1 spacing gap + top/bottom padding
    double minHeight = (cardHeight * 2) + gridSpacing + (gridPadding * 2);
    
    // Add device-specific buffer, making it more compact on small screens
    switch (deviceSize) {
      case DeviceSize.compact:
        // Make deck area more compact on small screens by reducing buffer
        minHeight += scaleHeight(context, 8); // Minimal buffer for compact screens
        break;
      case DeviceSize.standard:
        minHeight += scaleHeight(context, 12); // Moderate buffer for iPhone 16
        break;
      case DeviceSize.large:
        minHeight += scaleHeight(context, 15); // Comfortable buffer for large screens
        break;
    }
    
    return minHeight;
  }
  
  /// Get responsive grid column count for deck area
  static int getDeckGridColumnCount(BuildContext context) {
    // Always use 6 columns for 2 rows × 6 cards = 12 cards total
    // This gives us a wider layout with bigger cards than 3 rows × 4 cards
    return 6;
  }
  
  /// Get responsive grid aspect ratio for deck cards
  static double getDeckGridAspectRatio(BuildContext context) {
    final cardDims = getBattlefieldCardDimensions(context);
    // Use actual card dimensions to maintain proper proportions
    return cardDims.width / cardDims.height;
  }
  
  /// Get responsive grid spacing for deck area
  static double getDeckGridSpacing(BuildContext context) {
    // Virtually no spacing to maximize card size
    return 0.5;
  }
  
  /// Get responsive grid padding for deck area
  static double getDeckGridPadding(BuildContext context) {
    // Minimal padding to maximize card space
    return 1.0;
  }
  
  /// Get responsive deck builder layout padding
  static EdgeInsets getDeckBuilderPadding(BuildContext context) {
    final deviceSize = getDeviceSize(context);
    final statusBarHeight = MediaQuery.of(context).padding.top;
    final bottomSafeArea = MediaQuery.of(context).padding.bottom;
    
    switch (deviceSize) {
      case DeviceSize.compact:
        // Account for top deck actions bar and bottom navigation on small screens with extra safe space
        return EdgeInsets.only(
          top: statusBarHeight + scaleHeight(context, 110), // Status bar + deck actions bar + extra safe space
          bottom: bottomSafeArea + scaleHeight(context, 115), // Navigation + safe area + extra safe space
        );
      case DeviceSize.standard:
        return EdgeInsets.only(
          top: scaleHeight(context, 155), // Original iPhone 16 values
          bottom: scaleHeight(context, 100),
        );
      case DeviceSize.large:
        return EdgeInsets.only(
          top: scaleHeight(context, 170), // Slightly more padding for luxury feel
          bottom: scaleHeight(context, 110),
        );
    }
  }

  /// Get responsive padding specifically for the Draft Active tab.
  /// Accounts for the additional profile header + tab navigator above the content
  /// and ensures the deck area appears directly under it with enough bottom room
  /// for the options grid and bottom navigation.
  static EdgeInsets getDraftActivePadding(BuildContext context) {
    final deviceSize = getDeviceSize(context);
    final statusBarHeight = MediaQuery.of(context).padding.top;
    final bottomSafeArea = MediaQuery.of(context).padding.bottom;

    switch (deviceSize) {
      case DeviceSize.compact:
        return EdgeInsets.only(
          top: statusBarHeight + scaleHeight(context, 96),
          bottom: bottomSafeArea + scaleHeight(context, 96),
        );
      case DeviceSize.standard:
        return EdgeInsets.only(
          top: scaleHeight(context, 130),
          bottom: scaleHeight(context, 92),
        );
      case DeviceSize.large:
        return EdgeInsets.only(
          top: scaleHeight(context, 145),
          bottom: scaleHeight(context, 100),
        );
    }
  }
  
  // === CARD COLLECTION RESPONSIVE SYSTEM ===
  
  /// Get responsive grid column count for card collection
  /// Always uses standard/large sizing to avoid cramped layouts on small devices
  static int getCollectionGridColumnCount(BuildContext context) {
    final deviceSize = getDeviceSize(context);
    switch (deviceSize) {
      case DeviceSize.compact:
        return 4; // Use 4 columns for compact to maintain reasonable card size
      case DeviceSize.standard:
        return 5; // Original design for iPhone 16
      case DeviceSize.large:
        return 6; // More columns for large screens
    }
  }
  
  /// Get responsive grid aspect ratio for collection cards
  /// Always uses standard card dimensions for consistent appearance
  static double getCollectionGridAspectRatio(BuildContext context) {
    // Use consistent aspect ratio without any device-specific scaling
    // This ensures grid cells provide identical space for cards across all devices
    const double standardBaseWidth = 65.0; // Standard card width
    const double standardBaseHeight = standardBaseWidth / _cardAspectRatio; // Standard card height (2:3 ratio)
    return standardBaseWidth / standardBaseHeight; // Consistent aspect ratio for all devices
  }
  
  /// Get responsive grid spacing for collection
  /// Always uses standard spacing to avoid cramped appearance
  static double getCollectionGridSpacing(BuildContext context) {
    // Use consistent spacing without device-specific scaling
    return 4.0; // Fixed spacing for all devices
  }
  
  /// Get responsive grid padding for collection
  /// Always uses standard padding to maintain breathing room
  static double getCollectionGridPadding(BuildContext context) {
    // Use consistent padding without device-specific scaling
    return 4.0; // Fixed padding for all devices
  }
  
  /// Get responsive card scale for collection cards
  /// Always uses standard scaling for consistent card appearance
  static double getCollectionCardScale(BuildContext context) {
    // Use consistent scaling without device-specific calculations
    const double standardBaseWidth = 65.0; // Standard battlefield card width
    const double standardFullCardWidth = 120.0; // Standard full card width
    
    // Calculate base scale using consistent dimensions for all devices
    const double baseScale = standardBaseWidth / standardFullCardWidth;
    return baseScale * 0.95; // Use standard scale multiplier for all devices
  }
}

/// Card dimensions data class
class CardDimensions {
  final double width;
  final double height;
  
  const CardDimensions({required this.width, required this.height});
  
  /// Get aspect ratio (width/height)
  double get aspectRatio => width / height;
  
  /// Check if maintaining standard 2:3 ratio (with small tolerance)
  bool get isStandardRatio => (aspectRatio - (2.0/3.0)).abs() < 0.01;
}

/// Device size categories
enum DeviceSize {
  compact,   // ≤ 750px height (iPhone SE, small devices)
  standard,  // 751-920px height (iPhone 11 Pro, iPhone 11, iPhone 16, most phones)  
  large,     // > 920px height (iPhone Pro Max models)
} 
