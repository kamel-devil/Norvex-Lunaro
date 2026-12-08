import 'package:flutter/material.dart';
import 'package:kk_thotix_norvex_lunaro/features/auth/widgets/auth_ui.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:kk_thotix_norvex_lunaro/data/model/response_model.dart';
import 'package:kk_thotix_norvex_lunaro/features/splash/domain/models/config_model.dart';
import 'package:kk_thotix_norvex_lunaro/helper/email_checker_helper.dart';
import 'package:kk_thotix_norvex_lunaro/helper/route_healper.dart';
import 'package:kk_thotix_norvex_lunaro/localization/language_constrants.dart';
import 'package:kk_thotix_norvex_lunaro/features/auth/controllers/auth_controller.dart';
import 'package:kk_thotix_norvex_lunaro/features/splash/controllers/splash_controller.dart';
import 'package:kk_thotix_norvex_lunaro/main.dart';
import 'package:kk_thotix_norvex_lunaro/utill/dimensions.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/custom_button_widget.dart';
import 'package:kk_thotix_norvex_lunaro/common/basewidget/custom_textfield_widget.dart';
import 'package:provider/provider.dart';
import 'package:kk_thotix_norvex_lunaro/features/auth/enums/from_page.dart';

/// Step 1 of the password reset: the customer enters the email on the account
/// and a verification code is sent to it. The code is then checked on the
/// verification screen before the new password is set.
class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});
  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  TextEditingController? _userInputController;

  final GlobalKey<ScaffoldMessengerState> _key = GlobalKey();

  final GlobalKey<FormState> forgetFormKey = GlobalKey<FormState>();

  final ConfigModel config = Provider.of<SplashController>(Get.context!, listen: false).configModel!;

  @override
  void initState() {
    _userInputController = TextEditingController();
    final AuthController authProvider = Provider.of<AuthController>(context, listen: false);

    authProvider.clearVerificationMessage();
    authProvider.setIsLoading = false;
    authProvider.setIsPhoneVerificationButttonLoading = false;
    authProvider.toggleIsNumberLogin(value: false, isUpdate: false);
    super.initState();
  }

  @override
  void dispose() {
    _userInputController?.dispose();
    super.dispose();
  }

  Future<void> _sendCode(AuthController authProvider) async {
    final String email = _userInputController!.text.trim();

    if (email.isEmpty || EmailCheckerHelper.isNotValid(email)) {
      showCustomSnackBar(getTranslated('enter_valid_email_address', context), context);
      return;
    }

    final ResponseModel? response = await authProvider.forgetPassword(config: config, phoneOrEmail: email, type: 'email');
    if (!mounted) return;

    if (response != null && response.isSuccess) {
      showCustomSnackBar(response.message, context, isError: false);
      RouterHelper.getVerificationRoute(
        userInput: email,
        fromPage: FromPage.forgetPassword,
        action: RouteAction.push,
      );
    } else if (response != null) {
      showCustomSnackBar(response.message, context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _key,
      body: SafeArea(child: Consumer<AuthController>(
        builder: (context, authProvider, _) {
          return Form(
            key: forgetFormKey,
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 24), children: [

              AuthStepHeader(step: 1, total: 3, onBack: () => Navigator.pop(context)),
              const SizedBox(height: 36),

              AuthIllustration(
                icon: Icons.lock_reset_rounded,
                title: getTranslated('forget_password', context)!,
                description: Text(getTranslated('enter_email_for_password_reset', context)!),
              ),
              const SizedBox(height: 28),

              AuthFormCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                AuthFieldLabel(getTranslated('email', context) ?? ''),

                CustomTextFieldWidget(
                  hintText: '',
                  isShowBorder: true,
                  controller: _userInputController,
                  inputType: TextInputType.emailAddress,
                  showLabelText: false,
                ),
                const SizedBox(height: Dimensions.paddingSizeDefault),

                CustomButton(
                  isLoading: (authProvider.isLoading || authProvider.isForgotPasswordLoading),
                  buttonText: getTranslated('send', context),
                  onTap: () => _sendCode(authProvider),
                ),
              ])),
            ]),
          );
        },
      )),
    );
  }
}
