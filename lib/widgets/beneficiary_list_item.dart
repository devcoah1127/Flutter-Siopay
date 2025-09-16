import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:siopay/common.dart';
import 'package:siopay/models/beneficiary.dart';
import 'package:siopay/models/enums/beneficiaries_action.dart';
import 'package:siopay/network/network_result.dart';
import 'package:siopay/pages/beneficiaries/edit_beneficiary_page.dart';
import 'package:siopay/utils/utils.dart';
import 'package:siopay/l10n/app_localizations.dart';

class BeneficiaryListItem extends StatelessWidget {
  const BeneficiaryListItem(
      {super.key,
      required this.beneficiary,
      required this.refresh,
      this.action});
  final Beneficiary beneficiary;
  final BeneficiariesAction? action;
  final Function(dynamic) refresh;

  String _getInitials() {
    try {
      final firstName = beneficiary.firstName?.trim() ?? "";
      final lastName = beneficiary.lastName?.trim() ?? "";

      if (firstName.isEmpty) return '?';

      final firstInitial = firstName[0].toUpperCase();
      if (lastName.isEmpty) return firstInitial;

      return '$firstInitial ${lastName[0].toUpperCase()}';
    } catch (e) {
      return '?';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: InkWell(
        onTap: () async {
          if (action != null) {
            var res = await Utils.showBottom(context, _accounts(context),
                dismissible: true, showHandler: true);

            Navigator.of(context).pop(res);

            return;
          }

          var res = await pushWait(
              context,
              EditBeneficiaryPage(
                beneficiary: beneficiary,
                action: action,
              ));

          refresh(res);
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
          child: Row(
            children: [
              CircleAvatar(
                radius: 25.r,
                backgroundColor: theme.primaryColor.withOpacity(.4),
                child: Text(
                  _getInitials(),
                  style: theme.semiBoldTxt.copyWith(),
                ),
              ),
              Gap(15.w),
              Expanded(
                child: AutoSizeText(
                  '${beneficiary.firstName} ${beneficiary.lastName}',
                  style: theme.mediumTxt.copyWith(fontSize: 20.sp),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _accounts(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Size size = MediaQuery.sizeOf(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          Text(
            l10n.pickDestinationAccount,
            style: theme.boldTxt,
          ),
          Gap(30.h),
          Gap(20.h),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: () async {
                var res = await pushWait(
                    context,
                    EditBeneficiaryPage(
                      beneficiary: beneficiary,
                      action: action,
                    ));

                refresh(res);
              },
              style: theme.priBtnStyle.copyWith(
                  backgroundColor:
                      WidgetStatePropertyAll(Colors.grey.shade300)),
              child: Text(
                l10n.editBeneficiary,
                style: theme.mediumTxt,
              ),
            ),
          ),
          Gap(20.h)
        ],
      ),
    );
  }
}
