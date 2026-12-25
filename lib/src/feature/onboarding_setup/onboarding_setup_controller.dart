import 'package:app/domain/entities/onboarding_setup/custom_category.dart';
import 'package:app/domain/entities/onboarding_setup/cycle_day.dart';
import 'package:app/domain/entities/onboarding_setup/fixed_expense.dart';
import 'package:app/domain/entities/onboarding_setup/onboarding_setup_config.dart';
import 'package:app/domain/usecases/onboarding_setup_usecase.dart';
import 'package:app/models/onboarding/setup_user_budget_request_model.dart';
import 'package:app/src/core/constant/constant.dart';
import 'package:app/src/core/error/app_exception.dart';
import 'package:app/src/data/local/token_storage.dart';
import 'package:app/src/feature/budget/models/expense_model.dart';
import 'package:app/src/feature/onboarding_setup/widgets/category_icons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:get/get.dart';

enum SetupStep {
  method,
  analyticsCycleDay,
  incomeDay,

  /// Only when today is not payday.
  openingBalance,
  income,
  savingGoal,
  fixedExpenses,
  allocation,
  completion,
}

enum SetupValidationIssue {
  incomeMustBePositive,
  savingGoalNotBelowIncome,
  commitmentsExceedIncome,
  allocationOverBudget,
}

class OnboardingSetupController extends GetxController {
  OnboardingSetupController(
    this._usecase, {
    DateTime Function()? clock,
    Locale? deviceLocale,
    Future<String?> Function()? userId,
  }) : _clock = clock ?? DateTime.now,
       _userId = userId ?? SecureTokenStorage.instance.getUserId {
    final locale = deviceLocale ?? PlatformDispatcher.instance.locale;
    isInVietnam.value =
        locale.countryCode == 'VN' || locale.languageCode == 'vi';
  }

  final OnboardingSetupUsecase _usecase;
  final DateTime Function() _clock;
  final Future<String?> Function() _userId;

  DateTime get now => _clock();

  /// The salary advice only covers Vietnam so far.
  final RxBool isInVietnam = false.obs;

  /// What is left to spend until the next payday, when setup starts mid-cycle.
  final RxnDouble openingBalance = RxnDouble();

  /// A trial account only chooses its cycle day.
  final RxBool isTrial = false.obs;

  /// False until a saved half-finished setup has been read.
  final RxBool isReady = false.obs;

  static const double _amountTolerance = 0.5;

  static const List<double> savingGoalPresets = <double>[
    2000000,
    3000000,
    5000000,
  ];

  final Rxn<ExpenseManagementMode> mode = Rxn<ExpenseManagementMode>();
  final Rxn<CycleDay> analyticsCycleDay = Rxn<CycleDay>();
  final Rxn<CycleDay> incomeDay = Rxn<CycleDay>();
  final RxDouble monthlyIncome = 0.0.obs;
  final Rxn<SavingGoalChoice> savingGoalChoice = Rxn<SavingGoalChoice>();
  final RxDouble monthlySavingGoal = 0.0.obs;
  final RxList<FixedExpense> fixedExpenses = <FixedExpense>[].obs;
  final Rxn<BudgetAllocationMode> allocationMode = Rxn<BudgetAllocationMode>();

  final RxMap<String, double> manualAllocations = <String, double>{}.obs;

  final RxList<CustomCategory> customCategories = <CustomCategory>[].obs;

  final RxBool isAnalyticsCustomDayOpen = false.obs;
  final RxBool isIncomeCustomDayOpen = false.obs;

  final RxBool isSavingGoalCustom = false.obs;

  final RxInt stepIndex = 0.obs;
  final RxBool isSaving = false.obs;

  List<SetupStep> get steps {
    if (isTrial.value) {
      return const <SetupStep>[SetupStep.analyticsCycleDay];
    }
    return switch (mode.value) {
      null => const <SetupStep>[SetupStep.method],
      ExpenseManagementMode.analytics => const <SetupStep>[
        SetupStep.method,
        SetupStep.analyticsCycleDay,
      ],
      ExpenseManagementMode.budget => <SetupStep>[
        SetupStep.method,
        SetupStep.incomeDay,
        if (isMidCycle) SetupStep.openingBalance,
        SetupStep.income,
        SetupStep.savingGoal,
        SetupStep.fixedExpenses,
        SetupStep.allocation,
        SetupStep.completion,
      ],
    };
  }

  SetupStep get currentStep {
    final all = steps;
    return all[stepIndex.value.clamp(0, all.length - 1)];
  }

  /// Questions the counter counts; the review screen repeats the last one.
  int get questionCount {
    if (isTrial.value) return 1;
    return mode.value == ExpenseManagementMode.budget ? steps.length - 1 : 2;
  }

  int get stepNumber => (stepIndex.value + 1).clamp(1, questionCount);

  bool get isOnCompletion => currentStep == SetupStep.completion;

  /// The button saves here instead of moving on.
  bool get isLastStep =>
      isOnCompletion || currentStep == SetupStep.analyticsCycleDay;

  bool get canGoBack => stepIndex.value > 0;

  void goNext() {
    if (!canContinue) return;
    if (isLastStep) return;
    if (currentStep == SetupStep.allocation) {
      _freezeAllocations();
    }
    stepIndex.value = (stepIndex.value + 1).clamp(0, steps.length - 1);
    saveDraft();
  }

  void goBack() {
    if (!canGoBack) return;
    stepIndex.value = stepIndex.value - 1;
    saveDraft();
  }

  /// Restores a half-finished setup of this account, if there is one.
  Future<void> prepare({bool trial = false}) async {
    isTrial.value = trial;
    if (trial) mode.value = ExpenseManagementMode.analytics;
    try {
      final draft = await _usecase.readDraft();
      if (draft != null && draft['userId'] == await _userId()) {
        _restore(draft);
      }
    } catch (e) {
      debugPrint('Setup: draft not restored ($e)');
    }
    isReady.value = true;
  }

  Future<void> saveDraft() async {
    if (isSaving.value) return;
    try {
      await _usecase.saveDraft(<String, dynamic>{
        'userId': await _userId(),
        'mode': mode.value?.name,
        'analyticsCycleDay': analyticsCycleDay.value?.toJson(),
        'analyticsCustom': isAnalyticsCustomDayOpen.value,
        'incomeDay': incomeDay.value?.toJson(),
        'incomeCustom': isIncomeCustomDayOpen.value,
        'isInVietnam': isInVietnam.value,
        'openingBalance': openingBalance.value,
        'monthlyIncome': monthlyIncome.value,
        'savingGoalChoice': savingGoalChoice.value?.name,
        'monthlySavingGoal': monthlySavingGoal.value,
        'savingCustom': isSavingGoalCustom.value,
        'fixedExpenses': fixedExpenses.map((e) => e.toJson()).toList(),
        'allocationMode': allocationMode.value?.name,
        'manualAllocations': Map<String, double>.from(manualAllocations),
        'customCategories': customCategories.map((e) => e.toJson()).toList(),
        'step': currentStep.name,
      });
    } catch (e) {
      debugPrint('Setup: draft not saved ($e)');
    }
  }

  void _restore(Map<String, dynamic> draft) {
    T? named<T extends Enum>(List<T> values, Object? name) =>
        values.where((value) => value.name == name).firstOrNull;
    CycleDay? day(Object? json) =>
        json is Map ? CycleDay.fromJson(json.cast<String, dynamic>()) : null;
    List<Map<String, dynamic>> items(Object? json) => <Map<String, dynamic>>[
      for (final item in json as List? ?? const <Object?>[])
        (item as Map).cast<String, dynamic>(),
    ];
    double number(Object? json) => (json as num?)?.toDouble() ?? 0;

    if (!isTrial.value) {
      mode.value = named(ExpenseManagementMode.values, draft['mode']);
    }
    analyticsCycleDay.value = day(draft['analyticsCycleDay']);
    isAnalyticsCustomDayOpen.value = draft['analyticsCustom'] == true;
    incomeDay.value = day(draft['incomeDay']);
    isIncomeCustomDayOpen.value = draft['incomeCustom'] == true;
    isInVietnam.value = draft['isInVietnam'] == true;
    openingBalance.value = (draft['openingBalance'] as num?)?.toDouble();
    monthlyIncome.value = number(draft['monthlyIncome']);
    savingGoalChoice.value = named(
      SavingGoalChoice.values,
      draft['savingGoalChoice'],
    );
    monthlySavingGoal.value = number(draft['monthlySavingGoal']);
    isSavingGoalCustom.value = draft['savingCustom'] == true;
    fixedExpenses.assignAll(
      items(draft['fixedExpenses']).map(FixedExpense.fromJson),
    );
    allocationMode.value = named(
      BudgetAllocationMode.values,
      draft['allocationMode'],
    );
    manualAllocations.assignAll(<String, double>{
      for (final entry
          in (draft['manualAllocations'] as Map? ?? const {}).entries)
        entry.key as String: number(entry.value),
    });
    customCategories.assignAll(
      items(draft['customCategories']).map(CustomCategory.fromJson),
    );
    final step = named(SetupStep.values, draft['step']);
    final index = step == null ? -1 : steps.indexOf(step);
    stepIndex.value = index < 0 ? 0 : index;
  }

  void selectMode(ExpenseManagementMode value) => mode.value = value;

  void selectAnalyticsCycleDay(CycleDay value, {bool custom = false}) {
    analyticsCycleDay.value = value;
    isAnalyticsCustomDayOpen.value = custom;
  }

  void selectIncomeDay(CycleDay value, {bool custom = false}) {
    incomeDay.value = value;
    isIncomeCustomDayOpen.value = custom;
  }

  void openAnalyticsCustomDay() {
    isAnalyticsCustomDayOpen.value = true;
    analyticsCycleDay.value = null;
  }

  void openIncomeCustomDay() {
    isIncomeCustomDayOpen.value = true;
    incomeDay.value = null;
  }

  void setMonthlyIncome(double value) => monthlyIncome.value = value;

  void selectSavingGoalChoice(SavingGoalChoice value) {
    savingGoalChoice.value = value;
    if (value == SavingGoalChoice.skipped) {
      monthlySavingGoal.value = 0;
      isSavingGoalCustom.value = false;
    }
  }

  void selectSavingGoalPreset(double value) {
    savingGoalChoice.value = SavingGoalChoice.enabled;
    isSavingGoalCustom.value = false;
    monthlySavingGoal.value = value;
  }

  void openSavingGoalCustom() {
    savingGoalChoice.value = SavingGoalChoice.enabled;
    isSavingGoalCustom.value = true;
    if (savingGoalPresets.contains(monthlySavingGoal.value)) {
      monthlySavingGoal.value = 0;
    }
  }

  void setCustomSavingGoal(double value) {
    savingGoalChoice.value = SavingGoalChoice.enabled;
    monthlySavingGoal.value = value;
  }

  void addFixedExpense(String name, double amount) {
    fixedExpenses.add(
      FixedExpense(
        id: _clock().microsecondsSinceEpoch.toString(),
        name: name.trim(),
        amount: amount,
      ),
    );
    saveDraft();
  }

  void updateFixedExpense(String id, String name, double amount) {
    final index = fixedExpenses.indexWhere((item) => item.id == id);
    if (index == -1) return;
    fixedExpenses[index] = fixedExpenses[index].copyWith(
      name: name.trim(),
      amount: amount,
    );
    saveDraft();
  }

  void removeFixedExpense(String id) {
    fixedExpenses.removeWhere((item) => item.id == id);
    saveDraft();
  }

  void selectAllocationMode(BudgetAllocationMode value) {
    allocationMode.value = value;
    if (value == BudgetAllocationMode.manual && manualAllocations.isEmpty) {
      manualAllocations.assignAll(<String, double>{
        for (final category in SetupCategory.values) category.id: 0,
      });
    }
  }

  void setManualAllocation(SetupCategory category, double value) =>
      manualAllocations[category.id] = value;

  void addCustomCategory(String name, String iconKey, double amount) {
    customCategories.add(
      CustomCategory(
        id: 'custom_${_clock().microsecondsSinceEpoch}',
        name: name.trim(),
        iconKey: iconKey,
        amount: amount,
      ),
    );
    saveDraft();
  }

  void updateCustomCategory(
    String id,
    String name,
    String iconKey,
    double amount,
  ) {
    final index = customCategories.indexWhere((item) => item.id == id);
    if (index == -1) return;
    customCategories[index] = customCategories[index].copyWith(
      name: name.trim(),
      iconKey: iconKey,
      amount: amount,
    );
    saveDraft();
  }

  void removeCustomCategory(String id) {
    customCategories.removeWhere((item) => item.id == id);
    saveDraft();
  }

  double get totalFixedExpenses =>
      fixedExpenses.fold(0, (sum, item) => sum + item.amount);

  double get remainingBudget =>
      monthlyIncome.value - monthlySavingGoal.value - totalFixedExpenses;

  bool get hasNothingToAllocate => remainingBudget <= _amountTolerance;

  double get customCategoriesTotal =>
      customCategories.fold(0, (sum, item) => sum + item.amount);

  Map<String, double> get _customAllocations => <String, double>{
    for (final category in customCategories) category.id: category.amount,
  };

  Map<String, double> get automaticAllocations {
    final budget = remainingBudget - customCategoriesTotal;
    if (budget <= 0) {
      return <String, double>{
        for (final category in SetupCategory.values) category.id: 0,
        ..._customAllocations,
      };
    }
    final result = <String, double>{};
    for (final category in SetupCategory.values) {
      final share =
          ((budget * category.defaultShare) / 1000).roundToDouble() * 1000;
      result[category.id] = share;
    }
    return <String, double>{
      for (final category in SetupCategory.values)
        category.id: result[category.id]!,
      ..._customAllocations,
    };
  }

  Map<String, double> get _manualSplit => <String, double>{
    for (final category in SetupCategory.values)
      category.id: manualAllocations[category.id] ?? 0,
    ..._customAllocations,
  };

  Map<String, double> get effectiveAllocations {
    if (hasNothingToAllocate) {
      return <String, double>{
        for (final category in SetupCategory.values) category.id: 0,
        ..._customAllocations,
      };
    }
    return allocationMode.value == BudgetAllocationMode.manual
        ? _manualSplit
        : automaticAllocations;
  }

  double get allocatedTotal =>
      effectiveAllocations.values.fold(0, (sum, value) => sum + value);

  double get unallocatedAmount => remainingBudget - allocatedTotal;

  CycleDay? get cycleStartDay => mode.value == ExpenseManagementMode.budget
      ? incomeDay.value
      : analyticsCycleDay.value;

  bool get isMidCycle {
    if (mode.value != ExpenseManagementMode.budget) return false;
    final day = incomeDay.value;
    if (day == null) return false;
    final now = _clock();
    return now.day != day.resolveFor(now);
  }

  /// The first day after today on which a new cycle begins.
  DateTime get nextCycleStart =>
      (cycleStartDay ?? CycleDay.fromDay(now.day)).upcomingStarts(now).first;

  SetupValidationIssue? get validationIssue {
    switch (currentStep) {
      case SetupStep.income:
        return monthlyIncome.value > 0
            ? null
            : SetupValidationIssue.incomeMustBePositive;
      case SetupStep.savingGoal:
        if (savingGoalChoice.value != SavingGoalChoice.enabled) return null;
        if (monthlySavingGoal.value <= 0) return null;
        if (monthlySavingGoal.value >= monthlyIncome.value) {
          return SetupValidationIssue.savingGoalNotBelowIncome;
        }
        return null;
      case SetupStep.fixedExpenses:
        if (remainingBudget < -_amountTolerance) {
          return SetupValidationIssue.commitmentsExceedIncome;
        }
        return null;
      case SetupStep.allocation:
        // Money may be left unallocated; it can never be overspent.
        if (unallocatedAmount < -_amountTolerance) {
          return SetupValidationIssue.allocationOverBudget;
        }
        return null;
      case SetupStep.method:
      case SetupStep.analyticsCycleDay:
      case SetupStep.incomeDay:
      case SetupStep.openingBalance:
      case SetupStep.completion:
        return null;
    }
  }

  bool get canContinue {
    switch (currentStep) {
      case SetupStep.method:
        return mode.value != null;
      case SetupStep.analyticsCycleDay:
        return analyticsCycleDay.value != null;
      case SetupStep.incomeDay:
        return incomeDay.value != null;
      case SetupStep.openingBalance:
        return openingBalance.value != null;
      case SetupStep.income:
        return validationIssue == null;
      case SetupStep.savingGoal:
        if (savingGoalChoice.value == SavingGoalChoice.skipped) return true;
        if (savingGoalChoice.value != SavingGoalChoice.enabled) return false;
        return monthlySavingGoal.value > 0 && validationIssue == null;
      case SetupStep.fixedExpenses:
        return validationIssue == null;
      case SetupStep.allocation:
        if (validationIssue != null) return false;
        return hasNothingToAllocate || allocationMode.value != null;
      case SetupStep.completion:
        return true;
    }
  }

  void _freezeAllocations() {
    if (mode.value != ExpenseManagementMode.budget) return;
    if (allocationMode.value == BudgetAllocationMode.automatic) {
      final split = automaticAllocations;
      manualAllocations.assignAll(<String, double>{
        for (final category in SetupCategory.values)
          category.id: split[category.id] ?? 0,
      });
    }
  }

  OnboardingSetupConfig? buildConfig() {
    final selectedMode = mode.value;
    final startDay = cycleStartDay;
    if (selectedMode == null || startDay == null) return null;
    final isBudget = selectedMode == ExpenseManagementMode.budget;
    return OnboardingSetupConfig(
      mode: selectedMode,
      cycleStartDay: startDay,
      monthlyIncome: isBudget ? monthlyIncome.value : 0,
      monthlySavingGoal: isBudget ? monthlySavingGoal.value : 0,
      fixedExpenses: isBudget
          ? List<FixedExpense>.unmodifiable(fixedExpenses)
          : const <FixedExpense>[],
      allocationMode: isBudget ? allocationMode.value : null,
      customCategories: isBudget
          ? List<CustomCategory>.unmodifiable(customCategories)
          : const <CustomCategory>[],
      budgetAllocations: isBudget
          ? Map<String, double>.unmodifiable(effectiveAllocations)
          : const <String, double>{},
      completedAt: _clock(),
    );
  }

  List<SetupUserBudgetRequestModel> budgetRequests({
    required String Function(SetupCategory category) categoryName,
    required String fixedCostCategoryName,
  }) {
    if (mode.value != ExpenseManagementMode.budget) return const [];
    final allocations = effectiveAllocations;
    return <SetupUserBudgetRequestModel>[
      for (final item in fixedExpenses)
        SetupUserBudgetRequestModel(
          typeCost: Constants.fixedCost,
          nameCost: item.name,
          amount: item.amount.round(),
          categoriesName: fixedCostCategoryName,
          stringIcon: SetupCategoryIcons.fixedCost,
        ),
      for (final category in SetupCategory.values)
        if ((allocations[category.id] ?? 0) > 0)
          SetupUserBudgetRequestModel(
            typeCost: Constants.flexibleCosts,
            nameCost: categoryName(category),
            amount: allocations[category.id]!.round(),
            categoriesName: categoryName(category),
            stringIcon: ExpenseCategory.getById(category.id).emoji,
          ),
      for (final category in customCategories)
        if (category.amount > 0)
          SetupUserBudgetRequestModel(
            typeCost: Constants.flexibleCosts,
            nameCost: category.name,
            amount: category.amount.round(),
            categoriesName: category.name,
            stringIcon: SetupCategoryIcons.resolve(category.iconKey),
          ),
    ];
  }

  Future<bool> persist({
    required String Function(SetupCategory category) categoryName,
    required String fixedCostCategoryName,
    required void Function(String message) showError,
    required String fallbackError,
  }) async {
    final config = buildConfig();
    if (config == null) return false;
    isSaving.value = true;
    try {
      final saved = await _usecase.completeSetup(
        config,
        countryCode: isInVietnam.value ? 'VN' : null,
        openingBalance: isMidCycle ? openingBalance.value?.round() : null,
        budgets: budgetRequests(
          categoryName: categoryName,
          fixedCostCategoryName: fixedCostCategoryName,
        ),
      );
      if (!saved) showError(fallbackError);
      return saved;
    } on AppException catch (e) {
      showError(e.message.isNotEmpty ? e.message : fallbackError);
      return false;
    } catch (_) {
      showError(fallbackError);
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}
