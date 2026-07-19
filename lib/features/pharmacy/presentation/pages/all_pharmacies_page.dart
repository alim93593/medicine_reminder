import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:medicine_reminder/core/localization/locale_keys.dart';
import 'package:medicine_reminder/core/router/route_names.dart';
import 'package:medicine_reminder/core/theme/app_palette.dart';
import 'package:medicine_reminder/core/theme/app_text_styles.dart';
import 'package:medicine_reminder/core/utils/validators.dart';
import 'package:medicine_reminder/core/widgets/app_bar.dart';
import 'package:medicine_reminder/core/widgets/app_empty_state.dart';
import 'package:medicine_reminder/core/widgets/app_error_widget.dart';
import 'package:medicine_reminder/core/widgets/app_gradient_scaffold.dart';
import 'package:medicine_reminder/core/widgets/app_shimmer.dart';
import 'package:medicine_reminder/core/widgets/app_toast.dart';
import 'package:medicine_reminder/core/widgets/custom_text_field.dart';
import 'package:medicine_reminder/features/pharmacy/domain/entities/pharmacy_entity.dart';
import 'package:medicine_reminder/features/pharmacy/presentation/cubit/pharmacy_cubit.dart';
import 'package:medicine_reminder/features/pharmacy/presentation/cubit/pharmacy_state.dart';

class AllPharmaciesPage extends HookWidget {
  const AllPharmaciesPage({super.key});

  @override
  Widget build(BuildContext context) {
    context.locale;
    final searchController = useTextEditingController();
    final searchQuery = useState('');

    return GradientScaffold(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppAppBar(
          title: LocaleKeys.allPharmacies.tr(),
          backgroundColor: Colors.transparent,
          actions: [
            IconButton(
              onPressed: () {
                Navigator.pushNamed(context, RouteNames.addPharmacy);
              },
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              _buildSearchSection(context, searchController, searchQuery),
              Expanded(
                child: BlocConsumer<PharmacyCubit, PharmacyState>(
                  listener: (context, state) {
                    if (state.isError) {
                      AppToast.error(context, state.error?.tr() ?? '');
                    }
                  },
                  builder: (context, state) {
                    if (state.isLoading) {
                      return _buildLoading();
                    }
                    if (state.isError) {
                      return AppErrorWidget(
                        message: state.error?.tr() ?? '',
                        onRetry: () =>
                            context.read<PharmacyCubit>().loadPharmacies(),
                      );
                    }
                    final pharmacies = _filterPharmacies(
                      state.pharmacies,
                      searchQuery.value,
                    );
                    if (pharmacies.isEmpty) {
                      return AppEmptyState(
                        icon: Icons.local_pharmacy_outlined,
                        title: LocaleKeys.noPharmaciesTitle.tr(),
                        subtitle: LocaleKeys.noPharmaciesSubtitle.tr(),
                        actionLabel: LocaleKeys.addPharmacy.tr(),
                        onAction: () {
                          Navigator.pushNamed(context, RouteNames.addPharmacy);
                        },
                      );
                    }
                    return _buildPharmacyList(context, pharmacies);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<PharmacyEntity> _filterPharmacies(
    List<PharmacyEntity> pharmacies,
    String query,
  ) {
    if (query.isEmpty) return pharmacies;
    return pharmacies
        .where(
          (p) =>
              p.name.toLowerCase().contains(query.toLowerCase()) ||
              p.address.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
  }

  Widget _buildSearchSection(
    BuildContext context,
    TextEditingController searchController,
    ValueNotifier<String> searchQuery,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: CustomTextField(
        controller: searchController,
        hint: LocaleKeys.searchPharmacyHint.tr(),
        prefixIcon: const Icon(Icons.search_rounded),
        filled: true,
        onChanged: (value) {
          searchQuery.value = value;
        },
      ),
    );
  }

  Widget _buildPharmacyList(
    BuildContext context,
    List<PharmacyEntity> pharmacies,
  ) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      itemCount: pharmacies.length,
      itemBuilder: (context, index) {
        final pharmacy = pharmacies[index];
        return Padding(
          padding: EdgeInsets.only(bottom: 16.h),
          child: _buildPharmacyCard(context, pharmacy),
        );
      },
    );
  }

  Widget _buildPharmacyCard(BuildContext context, PharmacyEntity pharmacy) {
    return Dismissible(
      key: Key(pharmacy.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20.w),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(LocaleKeys.deletePharmacy.tr()),
            content: Text(LocaleKeys.deletePharmacyConfirm.tr()),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(LocaleKeys.cancel.tr()),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(
                  LocaleKeys.confirm.tr(),
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) {
        context.read<PharmacyCubit>().deletePharmacy(pharmacy.id);
      },
      child: GestureDetector(
        onTap: () => _showEditDialog(context, pharmacy),
        child: Container(
          padding: EdgeInsets.all(20.r),
          decoration: BoxDecoration(
            color: AppPalette.white,
            borderRadius: BorderRadius.circular(24.r),
            boxShadow: [
              BoxShadow(
                color: AppPalette.black.withValues(alpha: 0.05),
                blurRadius: 10,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.r),
                decoration: const BoxDecoration(
                  color: Color(0xFFE3F2FD),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.local_pharmacy,
                  color: Colors.blue,
                  size: 20,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pharmacy.name, style: context.textStyles.bold16),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppPalette.grey500,
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Text(
                            pharmacy.address,
                            style: context.textStyles.regular14.copyWith(
                              color: AppPalette.grey600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(
                          Icons.phone_outlined,
                          size: 14,
                          color: AppPalette.grey500,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          pharmacy.phone,
                          style: context.textStyles.regular14.copyWith(
                            color: AppPalette.grey600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: AppPalette.grey400,
                size: 24.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context, PharmacyEntity pharmacy) {
    final nameController = TextEditingController(text: pharmacy.name);
    final addressController = TextEditingController(text: pharmacy.address);
    final phoneController = TextEditingController(text: pharmacy.phone);
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(LocaleKeys.editPharmacy.tr()),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                controller: nameController,
                hint: LocaleKeys.pharmacyNameHint.tr(),
                validator: Validators.required,
              ),
              SizedBox(height: 12.h),
              CustomTextField(
                controller: addressController,
                hint: LocaleKeys.pharmacyAddressHint.tr(),
                validator: Validators.required,
              ),
              SizedBox(height: 12.h),
              CustomTextField(
                controller: phoneController,
                hint: LocaleKeys.pharmacyPhoneHint.tr(),
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _showDeleteConfirmation(context, pharmacy);
            },
            child: Text(
              LocaleKeys.deletePharmacy.tr(),
              style: TextStyle(color: Colors.red),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(LocaleKeys.cancel.tr()),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final updated = PharmacyEntity(
                  id: pharmacy.id,
                  name: nameController.text.trim(),
                  address: addressController.text.trim(),
                  phone: phoneController.text.trim(),
                  createdAt: pharmacy.createdAt,
                  updatedAt: DateTime.now(),
                );
                context.read<PharmacyCubit>().updatePharmacy(updated);
                Navigator.pop(ctx);
              }
            },
            child: Text(LocaleKeys.saveChangesBtn.tr()),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, PharmacyEntity pharmacy) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(LocaleKeys.deletePharmacy.tr()),
        content: Text(LocaleKeys.deletePharmacyConfirm.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(LocaleKeys.cancel.tr()),
          ),
          TextButton(
            onPressed: () {
              context.read<PharmacyCubit>().deletePharmacy(pharmacy.id);
              Navigator.pop(ctx);
            },
            child: Text(
              LocaleKeys.confirm.tr(),
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      child: Column(
        children: List.generate(
          3,
          (index) => Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: AppShimmer(
              isLoading: true,
              child: Container(
                height: 90.h,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.r),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
