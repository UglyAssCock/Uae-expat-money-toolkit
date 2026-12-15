#!/usr/bin/env python3
"""Single source of truth for UI strings in English and Arabic.

Run `python3 tool/l10n_source.py` to regenerate lib/l10n/app_en.arb and
lib/l10n/app_ar.arb. You can also edit the .arb files directly in the GitHub
web editor; this script is only a convenience for bulk edits.

Each entry: key: (english, arabic) or key: (english, arabic, {placeholder: type}).
"""
import json
import os

S = {}


def add(key, en, ar, ph=None):
    assert key not in S, key
    S[key] = (en, ar, ph or {})


# --------------------------------------------------------------------- general
add('appName', 'UAE Expat Money Toolkit', 'دليل المغترب المالي في الإمارات')
add('tagline', 'Your financial companion for living and working in the UAE.',
    'رفيقك المالي للعيش والعمل في الإمارات.')
add('currencyAed', 'AED', 'درهم')
add('cancel', 'Cancel', 'إلغاء')
add('exit', 'Exit', 'خروج')
add('exitTitle', 'Do you want to exit the application?', 'هل تريد الخروج من التطبيق؟')
add('save', 'Save', 'حفظ')
add('share', 'Share', 'مشاركة')
add('delete', 'Delete', 'حذف')
add('clear', 'Clear', 'مسح')
add('reset', 'Reset', 'إعادة تعيين')
add('resetTitle', 'Reset this calculator?', 'إعادة تعيين هذه الحاسبة؟')
add('resetMessage', 'All values on this screen will return to their defaults.',
    'ستعود جميع القيم في هذه الشاشة إلى قيمها الافتراضية.')
add('done', 'Done', 'تم')
add('next', 'Next', 'التالي')
add('back', 'Back', 'رجوع')
add('skip', 'Skip', 'تخطي')
add('getStarted', 'Get Started', 'ابدأ الآن')
add('name', 'Name', 'الاسم')
add('item', 'Item', 'البند')
add('total', 'Total', 'الإجمالي')
add('month', 'month', 'شهر')
add('perMonth', 'per month', 'شهريًا')
add('best', 'Best', 'الأفضل')
add('compare', 'Compare', 'قارن')
add('remaining', 'Remaining', 'المتبقي')
add('progress', 'Progress', 'التقدم')
add('savings', 'Savings', 'الادخار')
add('selectDate', 'Select a date', 'اختر تاريخًا')
add('daysUnit', 'days', 'يوم')
add('couldNotOpen', 'Could not open this link on your device.', 'تعذر فتح هذا الرابط على جهازك.')
add('estimateTooltip', 'Editable estimate - not an official fee', 'تقدير قابل للتعديل - ليس رسمًا رسميًا')
add('estimateVerify', 'Estimate. Verify the current fee before paying.', 'تقدير. تحقق من الرسوم الحالية قبل الدفع.')
add('estimatesEditable', 'Pre-filled values are editable estimates, not official fees.',
    'القيم المعبأة مسبقًا تقديرات قابلة للتعديل وليست رسومًا رسمية.')
add('estimatesOnly', 'Estimates only', 'تقديرات فقط')
add('enterQuotedAmount', 'Enter the amount quoted to you; this fee varies.',
    'أدخل المبلغ المعروض عليك؛ هذه الرسوم متغيرة.')
add('lastReviewed', 'Last reviewed: {date}', 'آخر مراجعة: {date}', {'date': 'String'})
add('feesEstimateNote', 'Default figures are illustrative estimates prepared on {date}. They are not official government prices.',
    'الأرقام الافتراضية تقديرات توضيحية أُعدت بتاريخ {date}، وليست أسعارًا حكومية رسمية.', {'date': 'String'})
add('disclaimerTitle', 'Disclaimer', 'إخلاء مسؤولية')
add('disclaimerText',
    'This application provides financial estimates and general information for educational purposes. It is not a government application, legal service, financial institution, or official fee calculator. Always verify important figures with the relevant UAE authorities.',
    'يقدم هذا التطبيق تقديرات مالية ومعلومات عامة لأغراض تعليمية. وهو ليس تطبيقًا حكوميًا ولا خدمة قانونية ولا مؤسسة مالية ولا حاسبة رسوم رسمية. تحقق دائمًا من الأرقام المهمة لدى الجهات المختصة في الإمارات.')
add('notGovernmentApp', 'Independent app. Not affiliated with any UAE government entity.',
    'تطبيق مستقل، غير تابع لأي جهة حكومية في الإمارات.')

# errors
add('errRequired', 'This field is required', 'هذا الحقل مطلوب')
add('errNegative', 'Value cannot be negative', 'لا يمكن أن تكون القيمة سالبة')
add('errPositive', 'Enter a value greater than zero', 'أدخل قيمة أكبر من صفر')
add('errEndBeforeStart', 'The end date must be after the start date', 'يجب أن يكون تاريخ الانتهاء بعد تاريخ البدء')
add('errFutureStart', 'The start date cannot be in the future', 'لا يمكن أن يكون تاريخ البدء في المستقبل')
add('errTooLarge', 'This value is too large', 'هذه القيمة كبيرة جدًا')
add('errOutOfRange', 'Value is outside the allowed range', 'القيمة خارج النطاق المسموح')
add('errDateOutsideService', 'The date must fall within the employment period', 'يجب أن يقع التاريخ ضمن فترة العمل')

# --------------------------------------------------------------------- navigation
add('navHome', 'Home', 'الرئيسية')
add('navCalculators', 'Calculators', 'الحاسبات')
add('navPlanner', 'Planner', 'المخطط')
add('navSettings', 'Settings', 'الإعدادات')

# --------------------------------------------------------------------- onboarding
add('onb1Title', 'Welcome to UAE Expat Money Toolkit', 'مرحبًا بك في دليل المغترب المالي في الإمارات')
add('onb1Body', 'Everything you need to understand your money, manage expenses, and plan your financial life in the UAE.',
    'كل ما تحتاجه لفهم أموالك وإدارة مصاريفك والتخطيط لحياتك المالية في الإمارات.')
add('onb2Title', 'Calculate Your Real Salary', 'احسب راتبك الحقيقي')
add('onb2Body', 'Understand your salary, allowances, end-of-service benefits, and potential savings.',
    'افهم راتبك وبدلاتك ومكافأة نهاية الخدمة ومدخراتك المحتملة.')
add('onb3Title', 'Plan Your UAE Living Expenses', 'خطط لمصاريف معيشتك في الإمارات')
add('onb3Body', 'Estimate rent, utilities, transportation, visa expenses, and everyday costs.',
    'قدّر الإيجار والخدمات والمواصلات ورسوم التأشيرة والمصاريف اليومية.')
add('onb4Title', 'Make Smarter Financial Decisions', 'اتخذ قرارات مالية أذكى')
add('onb4Body', 'Compare emirates, plan your budget, and understand how much you can save.',
    'قارن بين الإمارات، وخطط لميزانيتك، واعرف كم يمكنك أن تدخر.')
add('noAccountNeeded', 'No account needed. Your data stays on your device.', 'لا حاجة لإنشاء حساب. تبقى بياناتك على جهازك.')

# --------------------------------------------------------------------- home
add('goodMorning', 'Good morning', 'صباح الخير')
add('goodAfternoon', 'Good afternoon', 'مساء الخير')
add('goodEvening', 'Good evening', 'مساء الخير')
add('offlinePrivate', 'OFFLINE AND PRIVATE', 'يعمل دون إنترنت وبخصوصية تامة')
add('dashboardTitle', 'Plan your money in the UAE with confidence', 'خطط لأموالك في الإمارات بثقة')
add('dashboardSubtitle', 'Salary, gratuity, rent, visas and living costs in one place.',
    'الراتب ومكافأة نهاية الخدمة والإيجار والتأشيرات وتكاليف المعيشة في مكان واحد.')
add('upcomingReminder', 'Next: {name} in {days} days', 'التالي: {name} بعد {days} يوم', {'name': 'String', 'days': 'int'})
add('startWithSalary', 'Check my salary', 'احسب راتبي')
add('addReminderShort', 'Add reminder', 'أضف تذكيرًا')
add('remindersCount', '{count} reminders', 'التذكيرات: {count}', {'count': 'int'})
add('savedCount', 'Saved results: {count}', 'النتائج المحفوظة: {count}', {'count': 'int'})
add('financialTools', 'Financial tools', 'الأدوات المالية')
add('featuredCalculator', 'Featured calculator', 'الحاسبة المميزة')
add('featured', 'FEATURED', 'مميز')
add('featuredDesc', 'Estimate your monthly budget by emirate, household and lifestyle, then see what you can save.',
    'قدّر ميزانيتك الشهرية حسب الإمارة والأسرة ونمط الحياة، واعرف كم يمكنك أن تدخر.')
add('openCalculator', 'Open calculator', 'افتح الحاسبة')
add('financialTips', 'Useful financial tips', 'نصائح مالية مفيدة')
add('tip1Title', 'Pay yourself first', 'ادفع لنفسك أولًا')
add('tip1', 'Move a fixed amount to savings on salary day, before spending. Even 10 to 20 percent adds up quickly.',
    'حوّل مبلغًا ثابتًا إلى الادخار يوم استلام الراتب قبل الإنفاق. حتى 10 إلى 20 بالمئة تتراكم بسرعة.')
add('tip2Title', 'Know your basic salary', 'اعرف راتبك الأساسي')
add('tip2', 'End-of-service gratuity is calculated on basic salary, not total salary. Check the split in your offer letter.',
    'تُحسب مكافأة نهاية الخدمة على الراتب الأساسي وليس الإجمالي. راجع التوزيع في عرض العمل.')
add('tip3Title', 'Plan for move-in cash', 'جهّز نقود الانتقال')
add('tip3', 'Deposits, agency commission and the first rent cheque are often due at once. Budget for them before signing.',
    'غالبًا ما تُستحق التأمينات وعمولة الوسيط وشيك الإيجار الأول دفعة واحدة. خطط لها قبل التوقيع.')
add('tip4Title', 'Compare transfer rates', 'قارن أسعار التحويل')
add('tip4', 'A small difference in the exchange rate can cost more than the transfer fee. Compare the amount received.',
    'قد يكلفك فرق بسيط في سعر الصرف أكثر من رسوم التحويل. قارن المبلغ الذي سيصل فعلًا.')
add('tip5Title', 'Never miss a renewal', 'لا تفوّت أي تجديد')
add('tip5', 'Late renewals can lead to fines. Add reminders for your visa, Emirates ID, tenancy and insurance.',
    'قد يؤدي التأخر في التجديد إلى غرامات. أضف تذكيرات للتأشيرة والهوية الإماراتية وعقد الإيجار والتأمين.')
add('calculatorsSubtitle', 'Every calculation runs on your device.', 'تتم جميع الحسابات على جهازك.')
add('savedResults', 'Saved results', 'النتائج المحفوظة')
add('savedEmpty', 'No saved results yet. Use Save on any calculator result.', 'لا توجد نتائج محفوظة بعد. استخدم زر الحفظ في أي حاسبة.')
add('deleteSaved', 'Delete saved result?', 'حذف النتيجة المحفوظة؟')
add('deleteSavedMessage', 'This result will be removed from your device.', 'ستُحذف هذه النتيجة من جهازك.')
add('coreCalculators', 'Core calculators', 'الحاسبات الأساسية')
add('movingAndComparing', 'Moving and comparing', 'الانتقال والمقارنة')
add('plannerSubtitle', 'Budget, save and stay on top of important dates.', 'خطط لميزانيتك وادخر وتابع المواعيد المهمة.')
add('budgetAndSavings', 'Budget and savings', 'الميزانية والادخار')
add('moneyAndCareer', 'Money and career', 'المال والعمل')
add('importantDates', 'Important dates', 'المواعيد المهمة')
add('plannerPrivacyNote', 'Planner data is stored only on this device. You can reset it any time in Settings.',
    'تُحفظ بيانات المخطط على هذا الجهاز فقط، ويمكنك إعادة تعيينها في أي وقت من الإعدادات.')

# --------------------------------------------------------------------- tools
tools = [
    ('Gratuity', 'End-of-Service Calculator', 'حاسبة مكافأة نهاية الخدمة', 'Gratuity under UAE law, DIFC and ADGM', 'المكافأة وفق قانون الإمارات ومركز دبي المالي وسوق أبوظبي'),
    ('Salary', 'Salary Calculator', 'حاسبة الراتب', 'Breakdown, take-home and offers', 'التفاصيل وصافي الراتب والعروض'),
    ('Rent', 'Rent & Moving Calculator', 'حاسبة الإيجار والانتقال', 'Move-in cash and first-year cost', 'نقود الانتقال وتكلفة السنة الأولى'),
    ('Visa', 'Visa & Emirates ID Calculator', 'حاسبة التأشيرة والهوية', 'Residency, family and renewals', 'الإقامة والأسرة والتجديد'),
    ('CostOfLiving', 'Cost of Living Calculator', 'حاسبة تكلفة المعيشة', 'Monthly budget by emirate', 'الميزانية الشهرية حسب الإمارة'),
    ('Planner', 'UAE Financial Planner', 'المخطط المالي', 'Budget, goals and reminders', 'الميزانية والأهداف والتذكيرات'),
    ('First30', 'First 30 Days in UAE', 'أول 30 يومًا في الإمارات', 'Arrival budget checklist', 'قائمة ميزانية الوصول'),
    ('Compare', 'Dubai vs Abu Dhabi vs Sharjah', 'دبي وأبوظبي والشارقة', 'Compare emirates side by side', 'قارن بين الإمارات'),
    ('Savings', 'Savings Calculator', 'حاسبة الادخار', 'Reach a savings goal', 'حقق هدف الادخار'),
    ('Remittance', 'Currency & Remittance Planner', 'مخطط العملات والتحويلات', 'Cost of sending money home', 'تكلفة تحويل الأموال'),
    ('Budget', 'Monthly Budget Planner', 'مخطط الميزانية الشهرية', 'Income, expenses and savings rate', 'الدخل والمصاريف ونسبة الادخار'),
    ('Emergency', 'Emergency Fund Calculator', 'حاسبة صندوق الطوارئ', '3, 6 or 12 months of expenses', 'مصاريف 3 أو 6 أو 12 شهرًا'),
    ('Offers', 'Job Offer Comparison', 'مقارنة عروض العمل', 'Compare two or more offers', 'قارن بين عرضين أو أكثر'),
    ('Reminders', 'Expiry Reminders', 'تذكيرات انتهاء الصلاحية', 'Visa, Emirates ID, tenancy, insurance', 'التأشيرة والهوية والإيجار والتأمين'),
]
for k, en, ar, den, dar in tools:
    add('tool' + k, en, ar)
    add('tool' + k + 'Desc', den, dar)

# results / actions
add('calculationBreakdown', 'Calculation breakdown', 'تفاصيل الحساب')
add('importantNotes', 'Important notes', 'ملاحظات مهمة')
add('detailedBreakdown', 'DETAILED BREAKDOWN', 'التفاصيل الكاملة')
add('saveResult', 'Save result', 'حفظ النتيجة')
add('savedConfirmation', 'Saved on this device', 'تم الحفظ على هذا الجهاز')
add('exportDetailedReport', 'Export detailed report', 'تصدير تقرير مفصل')
add('detailedReport', 'Detailed report', 'تقرير مفصل')
add('detailedReportExplain', 'Watch a short optional video ad to export the full report with every line of the breakdown and assumptions. The basic Share option is always free.',
    'شاهد إعلانًا قصيرًا اختياريًا لتصدير التقرير الكامل بجميع التفاصيل والافتراضات. خيار المشاركة العادي مجاني دائمًا.')
add('watchAndExport', 'Watch and export', 'شاهد وصدّر')
add('rewardNotEarned', 'The video was closed early, so the report was not exported.', 'أُغلق الفيديو مبكرًا، لذلك لم يُصدَّر التقرير.')
add('legalSource', 'Legal source', 'المرجع القانوني')
add('legalSources', 'Legal sources', 'المراجع القانونية')
add('assumptions', 'Assumptions', 'الافتراضات')
add('verifyOfficialFees', 'Verify official fees', 'تحقق من الرسوم الرسمية')
add('officialSourcesTitle', 'Where to verify fees', 'أين تتحقق من الرسوم')

# --------------------------------------------------------------------- gratuity
add('employmentDetails', 'Employment details', 'تفاصيل العمل')
add('jurisdiction', 'Employment jurisdiction', 'جهة الاختصاص')
add('jurFederal', 'UAE Labour Law', 'قانون العمل الإماراتي')
add('jurDifc', 'DIFC', 'مركز دبي المالي العالمي')
add('jurAdgm', 'ADGM', 'سوق أبوظبي العالمي')
add('basicMonthlySalary', 'Basic monthly salary', 'الراتب الأساسي الشهري')
add('basicSalaryHelper', 'Basic salary only, excluding housing and other allowances.', 'الراتب الأساسي فقط، دون بدل السكن والبدلات الأخرى.')
add('startDate', 'Start date', 'تاريخ البدء')
add('endDate', 'Last working day', 'آخر يوم عمل')
add('employmentType', 'Employment type', 'نوع العمل')
add('fullTime', 'Full-time', 'دوام كامل')
add('partTime', 'Part-time', 'دوام جزئي')
add('partTimePercent', 'Contracted hours vs full-time', 'ساعات العقد مقارنة بالدوام الكامل')
add('partTimeHelper', 'For example 50 if you work half of full-time hours.', 'مثلًا 50 إذا كنت تعمل نصف ساعات الدوام الكامل.')
add('unpaidAbsenceDays', 'Unpaid absence days', 'أيام الغياب دون أجر')
add('unpaidAbsenceHelper', 'Days of unpaid leave or absence are not counted as service.', 'لا تُحتسب أيام الإجازة أو الغياب دون أجر ضمن مدة الخدمة.')
add('altSchemeCovered', 'Enrolled in the alternative savings scheme', 'مشترك في نظام الادخار البديل')
add('altSchemeHelper', 'Optional federal scheme where the employer pays monthly contributions instead of gratuity.',
    'نظام اتحادي اختياري يدفع فيه صاحب العمل اشتراكات شهرية بدلًا من المكافأة.')
add('altSchemeJoinDate', 'Date you joined the scheme', 'تاريخ الانضمام إلى النظام')
add('adgmSchemeToggle', 'Employer pays into a pension or savings scheme', 'صاحب العمل يساهم في نظام تقاعد أو ادخار')
add('adgmSchemeHelper', 'If you chose a scheme instead of gratuity, gratuity is not estimated.', 'إذا اخترت نظامًا بدلًا من المكافأة فلن تُقدَّر المكافأة.')
add('dailyWageBasis', 'Daily wage method', 'طريقة حساب الأجر اليومي')
add('basis30', 'Basic / 30 days', 'الأساسي ÷ 30 يومًا')
add('basis365', 'Basic x 12 / 365 days', 'الأساسي × 12 ÷ 365 يومًا')
add('gratuityEmpty', 'Enter your basic salary and start date to see your estimate.', 'أدخل راتبك الأساسي وتاريخ البدء لعرض التقدير.')
add('estimatedGratuity', 'Estimated gratuity', 'المكافأة التقديرية')
add('dailyBasicWage', 'Daily basic wage', 'الأجر الأساسي اليومي')
add('schemeContributions', 'Estimated scheme contributions', 'اشتراكات النظام التقديرية')
add('totalEstimatedBenefit', 'Total estimated benefit', 'إجمالي المستحقات التقديرية')
add('servicePeriod', 'Service period', 'مدة الخدمة')
add('countedServiceDays', 'Counted service days', 'أيام الخدمة المحتسبة')
add('serviceYears', 'Service in years', 'الخدمة بالسنوات')
add('firstFiveYears', 'First five years', 'السنوات الخمس الأولى')
add('additionalYears', 'Additional years', 'السنوات الإضافية')
add('maximumLimit', 'Applicable maximum', 'الحد الأقصى المطبق')
add('noCap', 'No cap applied', 'لا يوجد حد أقصى')
add('periodText', '{years} y, {months} m, {days} d', '{years} سنة، {months} شهر، {days} يوم', {'years': 'int', 'months': 'int', 'days': 'int'})
add('yearsAtDays', '{years} years x {days} days', '{years} سنة × {days} يومًا', {'years': 'String', 'days': 'int'})
add('schemeYearsHint', 'Covered period: {years} years', 'الفترة المشمولة: {years} سنة', {'years': 'String'})
add('gratuityDisclaimer', 'This is an estimate, not an official settlement. Your final dues depend on your contract, any unpaid leave, deductions and the decision of your employer or the competent authority.',
    'هذا تقدير وليس تسوية رسمية. تعتمد مستحقاتك النهائية على عقدك والإجازات دون أجر والاستقطاعات وقرار صاحب العمل أو الجهة المختصة.')
add('gnNotEligible', 'Not eligible yet: at least one year of continuous service is generally required.', 'غير مستحق بعد: يُشترط عمومًا إتمام سنة خدمة متصلة على الأقل.')
add('gnCapApplied', 'Limited to the maximum of two years of basic wage.', 'تم تطبيق الحد الأقصى وهو أجر سنتين أساسي.')
add('gnPartTime', 'Part-time gratuity is reduced in proportion to contracted hours.', 'تُخفَّض مكافأة الدوام الجزئي بنسبة ساعات العقد.')
add('gnBasicOnly', 'Gratuity is based on the last basic wage only; allowances are excluded.', 'تُحسب المكافأة على آخر أجر أساسي فقط دون البدلات.')
add('gnAltScheme', 'Service before joining the savings scheme earns gratuity; service after it is covered by employer contributions of 5.83% (first 5 years) or 8.33% of basic wage.',
    'تُستحق المكافأة عن الخدمة قبل الانضمام لنظام الادخار، أما بعده فتغطيها اشتراكات صاحب العمل بنسبة 5.83% (أول 5 سنوات) أو 8.33% من الأجر الأساسي.')
add('gnReturnsExcluded', 'Investment returns on scheme contributions are not included and depend on the fund.', 'لا تشمل التقديرات عوائد الاستثمار، وهي تعتمد على الصندوق.')
add('gnDifcDews', 'Since February 2020 DIFC employers pay DEWS (or a qualifying scheme) contributions of 5.83% of basic wage, rising to 8.33% after five years of service.',
    'منذ فبراير 2020 يدفع أصحاب العمل في مركز دبي المالي اشتراكات خطة DEWS أو خطة مؤهلة بنسبة 5.83% من الأجر الأساسي، ترتفع إلى 8.33% بعد خمس سنوات خدمة.')
add('gnDifcPreDews', 'Gratuity for service before February 2020 is estimated on your current basic wage; the actual amount may use the wage at that time.',
    'تُقدَّر مكافأة الخدمة قبل فبراير 2020 على أساس راتبك الأساسي الحالي، وقد يُحسب المبلغ الفعلي على أجر تلك الفترة.')
add('gnAdgmNoCap', 'ADGM Employment Regulations 2024 removed the two-year cap that applied previously. Check your contract.',
    'ألغت لوائح التوظيف لسوق أبوظبي العالمي لعام 2024 حد السنتين الذي كان مطبقًا سابقًا. راجع عقدك.')
add('gnAdgmScheme', 'You indicated an employer scheme replaces gratuity, so no statutory gratuity is shown.', 'أشرت إلى أن نظام صاحب العمل يحل محل المكافأة، لذلك لا تُعرض مكافأة قانونية.')
add('gnPreLaw', 'Service before 2 February 2022 may be subject to transitional rules from the previous labour law, for example in resignation cases.',
    'قد تخضع الخدمة قبل 2 فبراير 2022 لأحكام انتقالية من قانون العمل السابق، مثل حالات الاستقالة.')
add('gnUnpaidAbsence', 'Unpaid absence days were excluded from the service period.', 'تم استبعاد أيام الغياب دون أجر من مدة الخدمة.')

# --------------------------------------------------------------------- salary
add('monthlyPackage', 'Monthly package', 'الحزمة الشهرية')
add('basicSalary', 'Basic salary', 'الراتب الأساسي')
add('housingAllowance', 'Housing allowance', 'بدل السكن')
add('transportAllowance', 'Transport allowance', 'بدل المواصلات')
add('foodAllowance', 'Food allowance', 'بدل الطعام')
add('otherAllowances', 'Other allowances', 'بدلات أخرى')
add('otherDeductions', 'Other monthly deductions', 'استقطاعات شهرية أخرى')
add('deductionsHelper', 'For example loan repayments or salary advances. Not everyone has deductions.', 'مثل أقساط القروض أو السلف. ليس لدى الجميع استقطاعات.')
add('pensionContribution', 'Pension contribution', 'اشتراك التقاعد')
add('pensionNone', 'None', 'لا يوجد')
add('pensionPercent', 'Percent of basic salary', 'نسبة من الراتب الأساسي')
add('pensionFixed', 'Fixed monthly amount', 'مبلغ شهري ثابت')
add('pensionRate', 'Pension rate', 'نسبة التقاعد')
add('pensionAmount', 'Pension amount', 'مبلغ التقاعد')
add('pensionHelper', 'Only applies to employees registered with a pension authority. Use the rate on your payslip.',
    'ينطبق فقط على الموظفين المسجلين لدى جهة تقاعد. استخدم النسبة الموجودة في كشف راتبك.')
add('salaryEmpty', 'Enter your basic salary to see the breakdown.', 'أدخل راتبك الأساسي لعرض التفاصيل.')
add('takeHomeMonthly', 'Estimated take-home pay', 'صافي الراتب التقديري')
add('grossMonthly', 'Total monthly salary', 'إجمالي الراتب الشهري')
add('annualGross', 'Annual gross income', 'الدخل السنوي الإجمالي')
add('annualNet', 'Annual estimated net income', 'صافي الدخل السنوي التقديري')
add('basicShare', 'Basic salary share', 'نسبة الراتب الأساسي')
add('allowancesShare', 'Allowances share', 'نسبة البدلات')
add('totalAllowances', 'Total allowances', 'إجمالي البدلات')
add('totalDeductions', 'Total deductions', 'إجمالي الاستقطاعات')
add('totalSalary', 'Total salary', 'إجمالي الراتب')
add('salaryComposition', 'Salary composition', 'مكونات الراتب')
add('salaryNoTaxNote', 'The UAE has no personal income tax on salaries.', 'لا توجد ضريبة دخل شخصية على الرواتب في الإمارات.')
add('salaryAssumptions', 'Deductions differ between employees. Only the deductions you enter are applied; nothing is assumed automatically.',
    'تختلف الاستقطاعات من موظف لآخر. تُطبَّق فقط الاستقطاعات التي تدخلها، ولا يُفترض شيء تلقائيًا.')
add('saveAsJobOffer', 'Save as a job offer to compare', 'احفظه كعرض عمل للمقارنة')
add('offerName', 'Offer name', 'اسم العرض')
add('offerNameHint', 'For example: Company A', 'مثلًا: الشركة أ')
add('offerDefaultName', 'Offer {number}', 'العرض {number}', {'number': 'int'})
add('offerSaved', 'Offer saved', 'تم حفظ العرض')
add('addOffer', 'Add offer', 'إضافة عرض')
add('editOffer', 'Edit offer', 'تعديل العرض')
add('saveOffer', 'Save offer', 'حفظ العرض')
add('deleteOffer', 'Delete offer?', 'حذف العرض؟')
add('deleteOfferMessage', 'This offer will be removed from your device.', 'سيُحذف هذا العرض من جهازك.')
add('offerIncomplete', 'Incomplete offer', 'عرض غير مكتمل')
add('offersIntro', 'Save two or three job offers to compare total salary, basic salary, allowances and take-home pay.',
    'احفظ عرضين أو ثلاثة لمقارنة إجمالي الراتب والأساسي والبدلات وصافي الراتب.')
add('offersEmpty', 'No offers yet. Tap Add offer to start.', 'لا توجد عروض بعد. اضغط إضافة عرض للبدء.')
add('offersNote', 'A higher basic salary also increases end-of-service gratuity. Consider benefits such as flights, medical cover and schooling too.',
    'الراتب الأساسي الأعلى يزيد أيضًا مكافأة نهاية الخدمة. ضع في الحسبان مزايا مثل تذاكر السفر والتأمين الصحي والتعليم.')
add('takeHomeComparison', 'Take-home pay comparison', 'مقارنة صافي الراتب')
add('comparisonTable', 'Comparison table', 'جدول المقارنة')
add('differenceVsBest', 'Difference vs best', 'الفرق عن الأفضل')
add('bestTakeHome', 'Highest take-home', 'أعلى صافي راتب')

# --------------------------------------------------------------------- rent
add('propertySection', 'Property', 'العقار')
add('emirate', 'Emirate', 'الإمارة')
add('propertyType', 'Property type', 'نوع العقار')
add('annualRent', 'Annual rent', 'الإيجار السنوي')
add('rentPrefillHelper', 'Pre-filled with a rough estimate. Enter the actual rent you are offered.', 'معبأ بتقدير تقريبي. أدخل الإيجار الفعلي المعروض عليك.')
add('numberOfCheques', 'Number of rent cheques', 'عدد شيكات الإيجار')
add('chequesCount', '{count} cheques', 'عدد الشيكات: {count}', {'count': 'int'})
add('moveInCosts', 'Move-in costs', 'تكاليف الانتقال')
add('securityDeposit', 'Security deposit', 'التأمين')
add('refundable', 'Refundable', 'قابل للاسترداد')
add('nonRefundable', 'Not refundable', 'غير قابل للاسترداد')
add('agencyCommission', 'Agency commission', 'عمولة الوسيط')
add('commissionHelper', 'Percent of annual rent. Often around 5% for brokered rentals.', 'نسبة من الإيجار السنوي، وغالبًا نحو 5% عند التعامل مع وسيط.')
add('vatOnCommission', 'Add 5% VAT to commission', 'إضافة ضريبة القيمة المضافة 5% على العمولة')
add('vat', 'VAT', 'ضريبة القيمة المضافة')
add('registrationFeeLabel', '{name} fee', 'رسوم {name}', {'name': 'String'})
add('municipalityFeePct', 'Municipality / housing fee', 'رسوم البلدية / السكن')
add('municipalityHelper', 'Percent of annual rent charged to expatriate tenants in some emirates, usually billed monthly.',
    'نسبة من الإيجار السنوي تُفرض على المستأجرين الوافدين في بعض الإمارات، وتُدفع عادة شهريًا.')
add('municipalityFee', 'Municipality / housing fee', 'رسوم البلدية / السكن')
add('utilityDepositLabel', '{provider} deposit', 'تأمين {provider}', {'provider': 'String'})
add('connectionFees', 'Connection fees', 'رسوم التوصيل')
add('movingCost', 'Moving expenses', 'تكاليف النقل')
add('otherOneTime', 'Other one-time costs', 'تكاليف أخرى لمرة واحدة')
add('monthlyCosts', 'Monthly costs', 'التكاليف الشهرية')
add('utilitiesBill', '{provider} bill', 'فاتورة {provider}', {'provider': 'String'})
add('chillerCooling', 'Chiller / cooling', 'التبريد المركزي')
add('rentEmpty', 'Enter the annual rent to see your costs.', 'أدخل الإيجار السنوي لعرض التكاليف.')
add('initialCashRequired', 'Initial cash required', 'النقد المطلوب مبدئيًا')
add('initialCashCaption', 'First cheque, deposits and one-time fees', 'الشيك الأول والتأمينات والرسوم لمرة واحدة')
add('monthlyAllIn', 'Monthly all-in', 'الإجمالي الشهري')
add('monthlyRentEquivalent', 'Monthly rent equivalent', 'ما يعادل الإيجار الشهري')
add('monthlyRecurring', 'Monthly recurring costs', 'التكاليف الشهرية المتكررة')
add('refundableDeposits', 'Refundable deposits', 'تأمينات مستردة')
add('nonRefundableFees', 'Non-refundable fees', 'رسوم غير مستردة')
add('initialCashSplit', 'Initial cash split', 'توزيع النقد المبدئي')
add('firstCheque', 'First rent cheque', 'شيك الإيجار الأول')
add('movingAndOther', 'Moving and other', 'النقل وأخرى')
add('oneTimeExpenses', 'One-time expenses', 'مصاريف لمرة واحدة')
add('firstYearCost', 'Total first-year accommodation cost', 'إجمالي تكلفة السكن في السنة الأولى')
add('firstYearHint', 'Excludes refundable deposits', 'لا يشمل التأمينات المستردة')
add('expenseExplanations', 'What each expense means', 'ماذا يعني كل مصروف')
add('explainDeposit', 'Held by the landlord and returned at the end of the tenancy, minus any damage. Commonly about 5% of annual rent for apartments and 10% for villas.',
    'يحتفظ به المالك ويُعاد في نهاية العقد بعد خصم أي أضرار. عادة نحو 5% من الإيجار السنوي للشقق و10% للفلل.')
add('explainCommission', 'Paid to the real estate agent when the tenancy is agreed. VAT at 5% applies to the commission.',
    'تُدفع للوسيط العقاري عند الاتفاق على العقد، وتُضاف إليها ضريبة القيمة المضافة 5%.')
add('explainRegistration', 'Official registration or attestation of the tenancy contract. The system and fee differ by emirate, so enter the amount you are quoted.',
    'تسجيل أو توثيق عقد الإيجار رسميًا. يختلف النظام والرسوم حسب الإمارة، لذا أدخل المبلغ المعروض عليك.')
add('explainMunicipality', 'Some emirates charge expatriate tenants a fee based on annual rent, usually added to the utility bill. Set to 0 if it does not apply.',
    'تفرض بعض الإمارات على المستأجرين الوافدين رسومًا بحسب الإيجار السنوي، تُضاف عادة إلى فاتورة الخدمات. اجعلها 0 إن لم تنطبق.')
add('explainUtilityDeposit', 'A refundable deposit to open an electricity and water account, returned when you close it.',
    'تأمين مسترد لفتح حساب الكهرباء والماء، يُعاد عند إغلاقه.')
add('explainCooling', 'Buildings with district cooling may bill air-conditioning separately from electricity.',
    'قد تُصدر المباني ذات التبريد المركزي فاتورة التكييف بشكل منفصل عن الكهرباء.')
add('explainCheques', 'Fewer cheques usually means more cash upfront but may lower the rent. The first cheque is due at signing.',
    'قلة عدد الشيكات تعني عادة دفعة أكبر مقدمًا وقد تخفض الإيجار. يُستحق الشيك الأول عند التوقيع.')
add('propStudio', 'Studio', 'استوديو')
add('propOneBed', '1-bedroom', 'غرفة نوم واحدة')
add('propTwoBed', '2-bedroom', 'غرفتا نوم')
add('propThreeBed', '3-bedroom', '3 غرف نوم')
add('propVilla', 'Villa', 'فيلا')
add('propShared', 'Shared accommodation', 'سكن مشترك')
add('utilDewa', 'DEWA', 'هيئة كهرباء ومياه دبي')
add('utilTaqa', 'TAQA distribution', 'طاقة للتوزيع')
add('utilSewa', 'SEWA', 'هيئة كهرباء ومياه وغاز الشارقة')
add('utilEtihadWe', 'Etihad Water & Electricity', 'الاتحاد للماء والكهرباء')
add('regEjari', 'Ejari', 'إيجاري')
add('regTawtheeq', 'Tawtheeq', 'توثيق')
add('regMunicipality', 'Tenancy attestation', 'توثيق عقد الإيجار')
add('emirateDubai', 'Dubai', 'دبي')
add('emirateAbuDhabi', 'Abu Dhabi', 'أبوظبي')
add('emirateSharjah', 'Sharjah', 'الشارقة')
add('emirateAjman', 'Ajman', 'عجمان')
add('emirateRak', 'Ras Al Khaimah', 'رأس الخيمة')
add('emirateFujairah', 'Fujairah', 'الفجيرة')
add('emirateUaq', 'Umm Al Quwain', 'أم القيوين')

# --------------------------------------------------------------------- visa
add('applicationDetails', 'Application details', 'تفاصيل الطلب')
add('visaCategory', 'Visa category', 'فئة التأشيرة')
add('visaEmployment', 'Employment residency', 'إقامة عمل')
add('visaFamily', 'Family sponsorship', 'كفالة الأسرة')
add('visaSpouse', 'Spouse sponsorship', 'كفالة الزوج أو الزوجة')
add('visaChild', 'Child sponsorship', 'كفالة الأبناء')
add('visaDomestic', 'Domestic worker sponsorship', 'كفالة عامل منزلي')
add('visaResidenceRenewal', 'Residence renewal', 'تجديد الإقامة')
add('visaEidRenewal', 'Emirates ID renewal', 'تجديد الهوية الإماراتية')
add('newApplication', 'New application', 'طلب جديد')
add('renewal', 'Renewal', 'تجديد')
add('familyMembers', 'Number of family members', 'عدد أفراد الأسرة')
add('eidValidityYears', 'Emirates ID validity (years)', 'مدة صلاحية الهوية (سنوات)')
add('insideUae', 'Applicant is already inside the UAE', 'مقدم الطلب داخل الإمارات')
add('insideUaeHelper', 'Adds a change-of-status cost instead of entering from abroad.', 'يضيف تكلفة تعديل الوضع بدلًا من الدخول من الخارج.')
add('includeInsurance', 'Include health insurance', 'تضمين التأمين الصحي')
add('includeInsuranceHelper', 'Health insurance is required for residency. Premiums vary widely by plan and age.', 'التأمين الصحي مطلوب للإقامة، وتختلف الأقساط كثيرًا حسب الخطة والعمر.')
add('employerPays', 'Employer pays', 'صاحب العمل يدفع')
add('employerPaysHelper', 'UAE Labour Law requires employers to bear employment visa costs.', 'يُلزم قانون العمل الإماراتي صاحب العمل بتحمل تكاليف تأشيرة العمل.')
add('employerPaysNote', 'Under UAE Labour Law, recruitment and employment residency costs are the employer\'s responsibility and must not be charged to the worker.',
    'وفقًا لقانون العمل الإماراتي، يتحمل صاحب العمل تكاليف الاستقدام وإقامة العمل ولا يجوز تحميلها للعامل.')
add('domesticWorkerNote', 'Domestic worker sponsorship has additional requirements and fees set by MOHRE and licensed recruitment centres. Verify with an approved centre.',
    'لكفالة العمالة المنزلية متطلبات ورسوم إضافية تحددها وزارة الموارد البشرية ومراكز الاستقدام المرخصة. تحقق لدى مركز معتمد.')
add('childMedicalNote', 'Children under 18 are generally not required to take the residency medical test, so it is not included.',
    'لا يُطلب عادة من الأبناء دون 18 عامًا إجراء الفحص الطبي للإقامة، لذلك لم يُدرج.')
add('costPerPerson', 'Cost per person', 'التكلفة لكل شخص')
add('eidPerYearHelper', 'Multiplied by the validity period in years.', 'تُضرب في مدة الصلاحية بالسنوات.')
add('viEntryPermit', 'Entry permit', 'تصريح الدخول')
add('viStatusChange', 'Change of status', 'تعديل الوضع')
add('viResidence', 'Residence visa issuance', 'إصدار الإقامة')
add('viEidPerYear', 'Emirates ID fee per year', 'رسوم الهوية لكل سنة')
add('viEidService', 'Emirates ID service fees', 'رسوم خدمات الهوية')
add('viMedical', 'Medical fitness test', 'فحص اللياقة الطبية')
add('viTyping', 'Typing and service centre fees', 'رسوم الطباعة ومركز الخدمة')
add('viInsurance', 'Health insurance', 'التأمين الصحي')
add('visaEstimateWarning', 'Government fees change and depend on visa type, emirate, validity, urgency and your circumstances. None of the default figures is an official fee. Check the final amount with ICP, GDRFA or your typing centre before paying.',
    'تتغير الرسوم الحكومية وتعتمد على نوع التأشيرة والإمارة ومدة الصلاحية والاستعجال وظروفك. لا يمثل أي رقم افتراضي رسمًا رسميًا. تحقق من المبلغ النهائي لدى الهيئة الاتحادية للهوية أو الإدارة العامة للإقامة أو مركز الطباعة قبل الدفع.')
add('totalEstimatedCost', 'Total estimated cost', 'إجمالي التكلفة التقديرية')
add('perPerson', 'Per person', 'لكل شخص')
add('persons', 'Persons', 'عدد الأشخاص')
add('payableByYou', 'Payable by you', 'المبلغ المستحق عليك')
add('visaCosts', 'Visa costs', 'تكاليف التأشيرة')
add('eidCosts', 'Emirates ID costs', 'تكاليف الهوية')
add('medicalCosts', 'Medical costs', 'تكاليف الفحص الطبي')
add('otherAdminCosts', 'Other administrative costs', 'تكاليف إدارية أخرى')
add('costSplit', 'Cost split', 'توزيع التكلفة')

# --------------------------------------------------------------------- cost of living
add('yourProfile', 'Your profile', 'ملفك')
add('monthlyNetIncome', 'Monthly take-home salary', 'صافي الراتب الشهري')
add('monthlyNetIncomeHelper', 'Optional. Used to calculate what you can save.', 'اختياري. يُستخدم لحساب ما يمكنك ادخاره.')
add('household', 'Household', 'الأسرة')
add('hhSingle', 'Single', 'أعزب')
add('hhCouple', 'Couple', 'زوجان')
add('hhCoupleOne', 'Couple with one child', 'زوجان وطفل')
add('hhCoupleTwo', 'Couple with two children', 'زوجان وطفلان')
add('hhCustom', 'Custom family size', 'حجم أسرة مخصص')
add('adults', 'Adults', 'البالغون')
add('children', 'Children', 'الأطفال')
add('accommodation', 'Accommodation', 'السكن')
add('accShared', 'Shared room', 'غرفة مشتركة')
add('accOneBed', 'One-bedroom apartment', 'شقة بغرفة نوم')
add('accTwoBed', 'Two-bedroom apartment', 'شقة بغرفتي نوم')
add('accThreeBed', 'Three-bedroom apartment', 'شقة بثلاث غرف نوم')
add('accWithFamily', 'Living with family', 'السكن مع العائلة')
add('livingStandard', 'Living standard', 'مستوى المعيشة')
add('stdBudget', 'Budget', 'اقتصادي')
add('stdComfortable', 'Comfortable', 'مريح')
add('stdPremium', 'Premium', 'فاخر')
add('presetsNote', 'Changing these options refreshes the estimates below. Edit any amount to match your situation.',
    'يؤدي تغيير هذه الخيارات إلى تحديث التقديرات أدناه. عدّل أي مبلغ ليناسب وضعك.')
add('groupHousing', 'Housing', 'السكن')
add('groupFood', 'Food', 'الطعام')
add('groupTransport', 'Transportation', 'المواصلات')
add('groupFamily', 'Family', 'الأسرة')
add('groupPersonal', 'Personal', 'المصاريف الشخصية')
add('ciRent', 'Rent', 'الإيجار')
add('ciElectricity', 'Electricity', 'الكهرباء')
add('ciWater', 'Water', 'الماء')
add('ciCooling', 'Cooling', 'التبريد')
add('ciInternet', 'Internet', 'الإنترنت')
add('ciGroceries', 'Groceries', 'البقالة')
add('ciRestaurants', 'Restaurants', 'المطاعم')
add('ciCoffee', 'Coffee and snacks', 'القهوة والوجبات الخفيفة')
add('ciPublicTransport', 'Public transport', 'المواصلات العامة')
add('ciFuel', 'Fuel', 'الوقود')
add('ciCarMaintenance', 'Car maintenance', 'صيانة السيارة')
add('ciParking', 'Parking', 'المواقف')
add('ciSalik', 'Road tolls (Salik / Darb)', 'رسوم الطرق (سالك / درب)')
add('ciTaxi', 'Taxi', 'سيارات الأجرة')
add('ciSchoolFees', 'School fees', 'الرسوم المدرسية')
add('ciChildcare', 'Childcare', 'رعاية الأطفال')
add('ciChildActivities', 'Children activities', 'أنشطة الأطفال')
add('ciMobile', 'Mobile phone', 'الهاتف المتحرك')
add('ciClothing', 'Clothing', 'الملابس')
add('ciEntertainment', 'Entertainment', 'الترفيه')
add('ciGym', 'Gym', 'النادي الرياضي')
add('ciHealthcare', 'Healthcare', 'الرعاية الصحية')
add('ciInsurance', 'Insurance', 'التأمين')
add('ciOther', 'Other expenses', 'مصاريف أخرى')
add('monthlyExpenses', 'Estimated monthly expenses', 'المصاريف الشهرية التقديرية')
add('annualExpenses', 'Estimated annual expenses', 'المصاريف السنوية التقديرية')
add('remainingSalary', 'Remaining salary', 'المتبقي من الراتب')
add('savingsRate', 'Savings percentage', 'نسبة الادخار')
add('monthlySavings', 'Monthly savings', 'الادخار الشهري')
add('annualSavings', 'Annual savings', 'الادخار السنوي')
add('shortfallWarning', 'Your expenses exceed your income by {amount} per month.', 'تتجاوز مصاريفك دخلك بمقدار {amount} شهريًا.', {'amount': 'String'})
add('spendingByCategory', 'Spending by category', 'الإنفاق حسب الفئة')
add('colAssumptions', 'Defaults are rough planning assumptions based on typical prices, scaled by emirate, household size and living standard. They are not survey data. Rents vary greatly by area.',
    'القيم الافتراضية افتراضات تخطيط تقريبية مبنية على أسعار نموذجية، ومعدلة حسب الإمارة وحجم الأسرة ومستوى المعيشة. وهي ليست بيانات مسحية، وتختلف الإيجارات كثيرًا حسب المنطقة.')

# --------------------------------------------------------------------- budget / planner
add('monthlyIncomeSection', 'Monthly income', 'الدخل الشهري')
add('monthlySalary', 'Monthly salary', 'الراتب الشهري')
add('bcUtilities', 'Utilities', 'الخدمات')
add('budgetEmpty', 'Enter your monthly salary to see your budget.', 'أدخل راتبك الشهري لعرض ميزانيتك.')
add('monthlyDeficit', 'Monthly deficit', 'العجز الشهري')
add('totalExpenses', 'Total expenses', 'إجمالي المصاريف')
add('whereMoneyGoes', 'Where your money goes', 'أين تذهب أموالك')
add('budgetTipDeficit', 'You are spending more than you earn. Start with the largest category and look for savings there.',
    'أنت تنفق أكثر مما تكسب. ابدأ بالفئة الأكبر وابحث عن فرص التوفير فيها.')
add('budgetTipGood', 'Great: you are saving 20% or more of your income.', 'ممتاز: أنت تدخر 20% أو أكثر من دخلك.')
add('budgetTipLow', 'Many planners suggest saving at least 20% of income. Small changes in housing or transport can help.',
    'ينصح كثير من المخططين بادخار 20% على الأقل من الدخل. قد تساعد تغييرات صغيرة في السكن أو المواصلات.')
add('essentialMonthlyExpenses', 'Essential monthly expenses', 'المصاريف الشهرية الأساسية')
add('essentialExpensesHelper', 'Rent, food, utilities, transport, school fees and loan payments.', 'الإيجار والطعام والخدمات والمواصلات والرسوم المدرسية وأقساط القروض.')
add('coverage', 'Coverage', 'مدة التغطية')
add('monthsCount', '{count} months', '{count} شهر', {'count': 'int'})
add('currentSavings', 'Current savings', 'المدخرات الحالية')
add('monthlySavingAmount', 'Amount you can save each month', 'المبلغ الذي يمكنك ادخاره شهريًا')
add('emergencyEmpty', 'Enter your essential monthly expenses.', 'أدخل مصاريفك الشهرية الأساسية.')
add('recommendedFund', 'Recommended emergency fund', 'صندوق الطوارئ الموصى به')
add('monthsOfExpenses', '{count} months of essential expenses', 'مصاريف أساسية لمدة {count} شهر', {'count': 'int'})
add('stillNeeded', 'Still needed', 'المبلغ المتبقي')
add('enterMonthlySaving', 'Enter a monthly saving amount to estimate the timeline.', 'أدخل مبلغ الادخار الشهري لتقدير المدة.')
add('goalReached', 'Goal reached.', 'تم بلوغ الهدف.')
add('monthsToGoal', 'About {count} months to reach your target.', 'نحو {count} شهر لبلوغ هدفك.', {'count': 'int'})
add('emergencyTip', 'Expats often keep a larger buffer because a job change can affect residency. Six months or more is a common target.',
    'غالبًا ما يحتفظ المغتربون باحتياطي أكبر لأن تغيير العمل قد يؤثر على الإقامة. ستة أشهر أو أكثر هدف شائع.')
add('savingsTarget', 'Savings target', 'هدف الادخار')
add('monthlyContribution', 'Monthly contribution', 'المساهمة الشهرية')
add('targetDateOptional', 'Target date (optional)', 'التاريخ المستهدف (اختياري)')
add('clearDate', 'Clear date', 'مسح التاريخ')
add('savingsEmpty', 'Enter a savings target to begin.', 'أدخل هدف الادخار للبدء.')
add('remainingAmount', 'Remaining amount', 'المبلغ المتبقي')
add('estimatedCompletion', 'Estimated completion: {date}', 'الإنجاز المتوقع: {date}', {'date': 'String'})
add('requiredMonthlySaving', 'Required monthly saving', 'الادخار الشهري المطلوب')
add('monthsToDeadline', 'Months to target date', 'الأشهر حتى التاريخ المستهدف')
add('savingsNoInterest', 'Calculations do not include interest or investment returns.', 'لا تشمل الحسابات الفوائد أو عوائد الاستثمار.')
add('rateVerifyWarning', 'No live exchange rates are used. Enter the rate quoted by your bank or exchange house and verify it before sending.',
    'لا تُستخدم أسعار صرف مباشرة. أدخل السعر الذي يعرضه بنكك أو شركة الصرافة وتحقق منه قبل التحويل.')
add('amountToSend', 'Amount to send', 'المبلغ المراد تحويله')
add('destinationCountry', 'Destination country', 'بلد الوجهة')
add('currencyCode', 'Currency code', 'رمز العملة')
add('destinationCurrencyShort', 'units', 'وحدة')
add('exchangeRateLabel', 'Exchange rate (1 AED = ? {code})', 'سعر الصرف (1 درهم = ? {code})', {'code': 'String'})
add('exchangeRateHelper', 'How many units of the destination currency you get for 1 AED.', 'عدد وحدات عملة الوجهة مقابل درهم واحد.')
add('transferFee', 'Transfer fee', 'رسوم التحويل')
add('percentFee', 'Percentage fee', 'رسوم بنسبة مئوية')
add('remittanceEmpty', 'Enter the amount and exchange rate.', 'أدخل المبلغ وسعر الصرف.')
add('estimatedReceived', 'Estimated amount received', 'المبلغ المتوقع وصوله')
add('totalAedRequired', 'Total AED required', 'إجمالي المبلغ المطلوب بالدرهم')
add('totalTransferCost', 'Total transfer cost', 'إجمالي تكلفة التحويل')
add('effectiveRate', 'Effective rate after fees', 'السعر الفعلي بعد الرسوم')
add('costPercent', 'Fees as % of total paid', 'الرسوم كنسبة من المدفوع')
add('rateUsed', 'Rate used', 'السعر المستخدم')

# first 30
add('first30Intro', 'Plan the cash you need for your first month. Tick items as you pay them; amounts are editable estimates for one person.',
    'خطط للنقد الذي تحتاجه في شهرك الأول. ضع علامة على البنود عند دفعها؛ المبالغ تقديرات قابلة للتعديل لشخص واحد.')
add('recommendedArrivalBudget', 'Recommended arrival budget', 'ميزانية الوصول الموصى بها')
add('arrivalBudgetCaption', 'Includes emergency money and a contingency buffer', 'تشمل نقود الطوارئ واحتياطيًا للطوارئ غير المتوقعة')
add('paidItems', 'Paid', 'المدفوع')
add('firstMonthCost', 'Estimated first-month cost', 'تكلفة الشهر الأول التقديرية')
add('minimumStartingFunds', 'Minimum starting funds', 'الحد الأدنى للأموال عند البدء')
add('emergencyReserve', 'Emergency reserve', 'احتياطي الطوارئ')
add('contingencyBuffer', 'Contingency buffer', 'احتياطي غير متوقع')
add('paidSoFar', 'Paid so far: {amount}', 'المدفوع حتى الآن: {amount}', {'amount': 'String'})
add('checklist', 'Checklist', 'قائمة المهام')
add('checklistHint', 'Tick an item when it is paid', 'ضع علامة عند الدفع')
add('contingencyPct', 'Contingency buffer', 'نسبة الاحتياطي')
add('contingencyHelper', 'Extra margin on top of planned costs for surprises.', 'هامش إضافي فوق التكاليف المخططة للمفاجآت.')
add('f30TempAccommodation', 'Temporary accommodation', 'سكن مؤقت')
add('f30InitialRent', 'Initial rent payment', 'دفعة الإيجار الأولى')
add('f30SecurityDeposit', 'Security deposit', 'التأمين')
add('f30Commission', 'Agency commission', 'عمولة الوسيط')
add('f30Transport', 'Transportation', 'المواصلات')
add('f30Food', 'Food', 'الطعام')
add('f30Sim', 'SIM card', 'شريحة الهاتف')
add('f30UtilityDeposits', 'Utility deposits', 'تأمينات الخدمات')
add('f30Household', 'Household essentials', 'مستلزمات المنزل')
add('f30Visa', 'Visa-related expenses', 'مصاريف التأشيرة')
add('f30Emergency', 'Emergency money', 'نقود الطوارئ')

# compare
add('selectEmirates', 'Emirates to compare', 'الإمارات للمقارنة')
add('selectEmiratesHint', 'Select two or more', 'اختر اثنتين أو أكثر')
add('selectAtLeastTwo', 'Select at least two emirates to compare.', 'اختر إمارتين على الأقل للمقارنة.')
add('compareAssumptionText', 'Figures are monthly estimates for a comfortable lifestyle and are fully editable. Results depend entirely on these assumptions; no emirate is always cheaper.',
    'الأرقام تقديرات شهرية لنمط معيشة مريح وقابلة للتعديل بالكامل. تعتمد النتائج كليًا على هذه الافتراضات؛ ولا توجد إمارة أرخص دائمًا.')
add('monthlyTotalByEmirate', 'Monthly total by emirate', 'الإجمالي الشهري حسب الإمارة')
add('compareConclusion', 'Under your assumptions, {cheapest} is lowest at {amount} per month, {spread} less than {highest}.',
    'وفق افتراضاتك، {cheapest} هي الأقل بمبلغ {amount} شهريًا، أي أقل من {highest} بمقدار {spread}.',
    {'cheapest': 'String', 'amount': 'String', 'highest': 'String', 'spread': 'String'})
add('editFiguresFor', 'Edit figures for {emirate}', 'تعديل أرقام {emirate}', {'emirate': 'String'})

# reminders
add('addReminder', 'Add reminder', 'إضافة تذكير')
add('editReminder', 'Edit reminder', 'تعديل التذكير')
add('saveReminder', 'Save reminder', 'حفظ التذكير')
add('reminderSaved', 'Reminder saved', 'تم حفظ التذكير')
add('deleteReminder', 'Delete reminder?', 'حذف التذكير؟')
add('deleteReminderMessage', 'The reminder and its scheduled notifications will be removed.', 'سيُحذف التذكير وإشعاراته المجدولة.')
add('reminderType', 'Type', 'النوع')
add('remVisa', 'Visa expiry', 'انتهاء التأشيرة')
add('remEid', 'Emirates ID expiry', 'انتهاء الهوية الإماراتية')
add('remTenancy', 'Tenancy contract expiry', 'انتهاء عقد الإيجار')
add('remInsurance', 'Insurance renewal', 'تجديد التأمين')
add('remOther', 'Other important date', 'موعد مهم آخر')
add('titleOptional', 'Title (optional)', 'العنوان (اختياري)')
add('expiryDate', 'Expiry or renewal date', 'تاريخ الانتهاء أو التجديد')
add('remindMe', 'Remind me', 'ذكّرني')
add('daysBefore', '{count} days before', 'قبل {count} يوم', {'count': 'int'})
add('onTheDayNote', 'You are also notified on the day itself at 9:00.', 'ستتلقى إشعارًا أيضًا في اليوم نفسه الساعة 9:00.')
add('notesOptional', 'Notes (optional)', 'ملاحظات (اختياري)')
add('remindersEmpty', 'No reminders yet.', 'لا توجد تذكيرات بعد.')
add('remindersInfo', 'Reminders are local notifications stored only on this device. Delivery depends on notification permission, battery optimisation and system settings, and may be delayed slightly.',
    'التذكيرات إشعارات محلية محفوظة على هذا الجهاز فقط. يعتمد وصولها على إذن الإشعارات وإعدادات توفير البطارية والنظام، وقد تتأخر قليلًا.')
add('notificationsOff', 'Notifications are turned off for this app, so reminders cannot alert you.', 'الإشعارات متوقفة لهذا التطبيق، لذا لن تنبهك التذكيرات.')
add('allowNotifications', 'Allow notifications', 'السماح بالإشعارات')
add('daysLeft', '{count} days left', 'متبقٍ {count} يوم', {'count': 'int'})
add('expiresToday', 'Expires today', 'ينتهي اليوم')
add('expiredDaysAgo', 'Expired {count} days ago', 'انتهى منذ {count} يوم', {'count': 'int'})
add('notifTitleSoon', '{name} is coming up', 'اقترب موعد {name}', {'name': 'String'})
add('notifTitleToday', '{name} is today', 'موعد {name} اليوم', {'name': 'String'})
add('notifBodyDays', '{count} days left. Plan your renewal now.', 'متبقٍ {count} يوم. خطط للتجديد الآن.', {'count': 'int'})
add('notifBodyToday', 'This date is today. Check what needs to be renewed.', 'هذا الموعد اليوم. تحقق مما يحتاج إلى تجديد.')

# --------------------------------------------------------------------- settings
add('appearance', 'Appearance', 'المظهر')
add('theme', 'Theme', 'السمة')
add('themeSystem', 'System Default', 'تلقائي حسب النظام')
add('themeLight', 'Light', 'فاتح')
add('themeDark', 'Dark', 'داكن')
add('language', 'Language', 'اللغة')
add('application', 'Application', 'التطبيق')
add('replayTutorial', 'Replay first-launch tutorial', 'إعادة عرض الدليل التعريفي')
add('privacyPolicy', 'Privacy policy', 'سياسة الخصوصية')
add('adPrivacyChoices', 'Ad privacy choices', 'خيارات خصوصية الإعلانات')
add('termsConditions', 'Terms and conditions', 'الشروط والأحكام')
add('aboutApp', 'About the application', 'حول التطبيق')
add('appVersion', 'App version', 'إصدار التطبيق')
add('feedback', 'Feedback', 'الملاحظات')
add('rateApp', 'Rate the App', 'تقييم التطبيق')
add('rateAppSubtitle', 'Opens the Google Play listing', 'يفتح صفحة التطبيق في Google Play')
add('shareApp', 'Share application', 'مشاركة التطبيق')
add('shareAppMessage', 'I use UAE Expat Money Toolkit to plan my finances in the UAE:', 'أستخدم دليل المغترب المالي لتخطيط أموالي في الإمارات:')
add('contactDeveloper', 'Contact developer', 'تواصل مع المطور')
add('contactNotConfigured', 'A contact address has not been set up yet. Please use the Google Play listing to send feedback.',
    'لم يُضبط عنوان تواصل بعد. يُرجى استخدام صفحة التطبيق في Google Play لإرسال ملاحظاتك.')
add('exitBehavior', 'Exit behavior', 'سلوك الخروج')
add('confirmBeforeExit', 'Confirm before exiting', 'تأكيد الخروج من التطبيق')
add('confirmBeforeExitSubtitle', 'Ask before closing the app with the back button', 'السؤال قبل إغلاق التطبيق بزر الرجوع')
add('dataManagement', 'Data management', 'إدارة البيانات')
add('clearSavedCalculations', 'Clear saved calculations', 'مسح الحسابات المحفوظة')
add('clearSavedMessage', 'All saved results will be permanently deleted from this device.', 'ستُحذف جميع النتائج المحفوظة نهائيًا من هذا الجهاز.')
add('resetPlanner', 'Reset financial planner', 'إعادة تعيين المخطط المالي')
add('resetPlannerMessage', 'Budget, emergency fund, savings goal, transfer, first 30 days and job offers will be cleared.',
    'سيتم مسح الميزانية وصندوق الطوارئ وهدف الادخار والتحويل وأول 30 يومًا وعروض العمل.')
add('clearAllData', 'Clear all local data', 'مسح جميع البيانات المحلية')
add('clearAllDataSubtitle', 'Deletes everything, including settings and reminders', 'يحذف كل شيء بما في ذلك الإعدادات والتذكيرات')
add('clearAllMessage', 'Everything stored by this app on your device will be deleted, reminders will be cancelled and the tutorial will show again. This cannot be undone.',
    'سيُحذف كل ما خزّنه التطبيق على جهازك، وستُلغى التذكيرات، وسيظهر الدليل التعريفي مجددًا. لا يمكن التراجع عن ذلك.')
add('deleteEverything', 'Delete everything', 'حذف كل شيء')

# legal
add('privacyEffective', 'Effective date: {date}', 'تاريخ السريان: {date}', {'date': 'String'})
add('openOnlineVersion', 'Open online version', 'فتح النسخة الإلكترونية')
add('privacyS1Title', 'Summary', 'ملخص')
add('privacyS1', 'UAE Expat Money Toolkit works without an account and without our own servers. The salaries, expenses, dates and other figures you enter are processed and stored only on your device.',
    'يعمل دليل المغترب المالي دون حساب ودون خوادم خاصة بنا. تتم معالجة الرواتب والمصاريف والتواريخ والأرقام الأخرى التي تدخلها وتخزينها على جهازك فقط.')
add('privacyS2Title', 'Data stored on your device', 'البيانات المخزنة على جهازك')
add('privacyS2', 'Settings (language, theme, exit confirmation, tutorial status), calculations you choose to save, planner values, job offers and reminders are stored in the app\'s private storage. We never receive them. They are deleted when you use the clear options in Settings or uninstall the app.',
    'تُخزَّن الإعدادات (اللغة والسمة وتأكيد الخروج وحالة الدليل)، والحسابات التي تختار حفظها، وقيم المخطط، وعروض العمل، والتذكيرات في التخزين الخاص بالتطبيق. لا نتلقاها أبدًا، وتُحذف عند استخدام خيارات المسح في الإعدادات أو إلغاء تثبيت التطبيق.')
add('privacyS3Title', 'Advertising', 'الإعلانات')
add('privacyS3', 'The app shows ads through Google AdMob. Google may collect and process device identifiers (such as the advertising ID), IP address, approximate location, and ad interaction data to serve and measure ads, as described in Google\'s privacy policy. Where required, you are asked for consent, and you can change your choices from Settings. Your financial inputs are never shared with advertisers.',
    'يعرض التطبيق إعلانات عبر Google AdMob. قد تجمع Google وتعالج معرّفات الجهاز (مثل المعرّف الإعلاني) وعنوان IP والموقع التقريبي وبيانات التفاعل مع الإعلانات لعرضها وقياسها، وفق سياسة خصوصية Google. يُطلب منك الموافقة عند الحاجة، ويمكنك تغيير اختياراتك من الإعدادات. لا تُشارك مدخلاتك المالية مع المعلنين أبدًا.')
add('privacyS4Title', 'Notifications', 'الإشعارات')
add('privacyS4', 'Reminders are scheduled locally on your device. The notification permission is used only to show the reminders you create.',
    'تُجدول التذكيرات محليًا على جهازك، ويُستخدم إذن الإشعارات فقط لعرض التذكيرات التي تنشئها.')
add('privacyS5Title', 'Permissions', 'الأذونات')
add('privacyS5', 'Internet access (for ads), notifications and restoring reminders after a restart. The app does not request access to contacts, photos, files, camera, microphone or precise location.',
    'الوصول إلى الإنترنت (للإعلانات)، والإشعارات، واستعادة التذكيرات بعد إعادة التشغيل. لا يطلب التطبيق الوصول إلى جهات الاتصال أو الصور أو الملفات أو الكاميرا أو الميكروفون أو الموقع الدقيق.')
add('privacyS6Title', 'Sharing', 'المشاركة')
add('privacyS6', 'When you tap Share, the text you see is passed to the app you select. Nothing is shared automatically.',
    'عند الضغط على مشاركة، يُمرَّر النص الظاهر إلى التطبيق الذي تختاره. لا تتم أي مشاركة تلقائيًا.')
add('privacyS7Title', 'Children and changes', 'الأطفال والتغييرات')
add('privacyS7', 'The app is intended for adults managing their finances. This policy may be updated; the effective date above shows the latest version.',
    'التطبيق موجه للبالغين الذين يديرون أموالهم. قد يتم تحديث هذه السياسة، ويوضح تاريخ السريان أعلاه أحدث نسخة.')
add('termsS1Title', 'Educational estimates', 'تقديرات لأغراض تعليمية')
add('termsS1', 'All results are estimates for general information and education. They are not legal, tax, financial or immigration advice.',
    'جميع النتائج تقديرات لأغراض المعلومات العامة والتعليم، وليست استشارة قانونية أو ضريبية أو مالية أو متعلقة بالهجرة.')
add('termsS2Title', 'No official status', 'ليس جهة رسمية')
add('termsS2', 'This is an independent application. It is not a government application, legal service, financial institution or official fee calculator, and it is not affiliated with any UAE authority.',
    'هذا تطبيق مستقل. ليس تطبيقًا حكوميًا ولا خدمة قانونية ولا مؤسسة مالية ولا حاسبة رسوم رسمية، وغير تابع لأي جهة في الإمارات.')
add('termsS3Title', 'Verify before acting', 'تحقق قبل التصرف')
add('termsS3', 'Laws, fees and rates change. Always verify important figures with the relevant authority, your employer, landlord or financial provider before making decisions.',
    'تتغير القوانين والرسوم والأسعار. تحقق دائمًا من الأرقام المهمة لدى الجهة المختصة أو صاحب العمل أو المالك أو مزود الخدمة المالية قبل اتخاذ القرارات.')
add('termsS4Title', 'Limitation of liability', 'حدود المسؤولية')
add('termsS4', 'The app is provided as is. To the extent permitted by law, the developer is not liable for losses arising from reliance on its estimates.',
    'يُقدَّم التطبيق كما هو. وبالقدر الذي يسمح به القانون، لا يتحمل المطور مسؤولية أي خسائر ناتجة عن الاعتماد على تقديراته.')
add('termsS5Title', 'Advertising', 'الإعلانات')
add('termsS5', 'The app is free and supported by ads. Optional rewarded ads unlock extra exports; core calculations are always free.',
    'التطبيق مجاني ومدعوم بالإعلانات. تتيح الإعلانات الاختيارية بمكافأة تصديرات إضافية، وتبقى الحسابات الأساسية مجانية دائمًا.')
add('aboutTitle', 'About', 'نبذة')
add('aboutBody', 'UAE Expat Money Toolkit helps people moving to or living in the United Arab Emirates understand salaries, end-of-service gratuity, rent, visa costs and living expenses. Everything works offline and stays on your device.',
    'يساعد دليل المغترب المالي المنتقلين إلى الإمارات والمقيمين فيها على فهم الرواتب ومكافأة نهاية الخدمة والإيجار وتكاليف التأشيرة ومصاريف المعيشة. يعمل كل شيء دون إنترنت ويبقى على جهازك.')
add('openSourceLicenses', 'Open-source licenses', 'تراخيص المصادر المفتوحة')


def build(lang):
    out = {'@@locale': lang}
    for key, (en, ar, ph) in S.items():
        out[key] = en if lang == 'en' else ar
        if lang == 'en' and ph:
            out['@' + key] = {'placeholders': {p: {'type': t} for p, t in ph.items()}}
    return out


if __name__ == '__main__':
    here = os.path.dirname(os.path.abspath(__file__))
    target = os.path.join(here, '..', 'lib', 'l10n')
    for lang in ('en', 'ar'):
        with open(os.path.join(target, f'app_{lang}.arb'), 'w', encoding='utf-8') as f:
            json.dump(build(lang), f, ensure_ascii=False, indent=2)
            f.write('\n')
    print(f'Wrote {len(S)} strings for en and ar.')
