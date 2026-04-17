import 'package:flutter/material.dart';
import 'package:form_field_validator/form_field_validator.dart';

import 'core/colors.dart' as colors;
import 'core/spacing.dart' as spacing;
import 'core/typography.dart' as typography;
import 'core/assets.dart' as assets;
import 'core/validators.dart' as validators;

const productDemoImg1 = assets.DemoImages.restaurant;
const productDemoImg2 = assets.DemoImages.restaurantInterior;
const productDemoImg3 = assets.DemoImages.restaurantFood;
const productDemoImg4 = assets.DemoImages.entertainment;
const productDemoImg5 = assets.DemoImages.services;
const productDemoImg6 = assets.DemoImages.shop;

const String sampleBrandName = assets.SampleData.brandName;
const String sampleProductName = assets.SampleData.productName;
const String sampleProductNameAlt = assets.SampleData.productNameAlt;

const grandisExtendedFont = typography.AppFonts.grandisExtended;

const Color primaryColor = colors.AppColors.primary;
const MaterialColor primaryMaterialColor = colors.AppColors.primaryMaterial;

const Color blackColor = colors.AppColors.black;
const Color blackColor80 = colors.AppColors.black80;
const Color blackColor60 = colors.AppColors.black60;
const Color blackColor40 = colors.AppColors.black40;
const Color blackColor20 = colors.AppColors.black20;
const Color blackColor10 = colors.AppColors.black10;
const Color blackColor5 = colors.AppColors.black5;

const Color whiteColor = colors.AppColors.white;
const Color whileColor80 = colors.AppColors.white80;
const Color whileColor60 = colors.AppColors.white60;
const Color whileColor40 = colors.AppColors.white40;
const Color whileColor20 = colors.AppColors.white20;
const Color whileColor10 = colors.AppColors.white10;
const Color whileColor5 = colors.AppColors.white5;

const Color greyColor = colors.AppColors.grey;
const Color lightGreyColor = colors.AppColors.greyLight;
const Color darkGreyColor = colors.AppColors.greyDark;

const Color purpleColor = colors.AppColors.purple;
const Color accentColor = colors.AppColors.accent;
const Color successColor = colors.AppColors.success;
const Color warningColor = colors.AppColors.warning;
const Color errorColor = colors.AppColors.error;
const Color backgroundDarkColor = colors.AppColors.backgroundDark;

// Stat card colors
const Color statCardPrimaryColor = colors.AppColors.statCardPrimary;
const Color statCardOrangeColor = colors.AppColors.statCardOrange;
const Color statCardBlueColor = colors.AppColors.statCardBlue;
const Color statCardAmberColor = colors.AppColors.statCardAmber;

const double defaultPadding = spacing.AppSpacing.defaultPadding;
const double tabHeaderContentGap = defaultPadding / 2;
const double primaryTabHeaderContentGap = defaultPadding * 0.75;
const double defaultBorderRadious = spacing.AppSpacing.defaultBorderRadius;
const Duration defaultDuration = spacing.AppDurations.defaultAnimation;

String? Function(String?) passwordValidator(BuildContext context) =>
    validators.AppValidators.password(context);

MultiValidator emaildValidator(BuildContext context) =>
    validators.AppValidators.email(context);

String? Function(String?) phoneValidator(BuildContext context) =>
    validators.AppValidators.phone(context);

const pasNotMatchErrorText = "пароли не совпадают";
