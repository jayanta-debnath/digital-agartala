import 'dart:async';

import 'package:common/utils/const.dart';
import 'package:common/utils/toaster.dart';
import 'package:common/widgets/loading_overlay.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:synchronized/synchronized.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginPage extends StatefulWidget {
  final String? appname;
  final String? slogan;
  final Image? wallpaper;
  final double? startPosition;
  final void Function() callbackLoginSuccess;

  const LoginPage({
    super.key,
    this.appname,
    this.slogan,
    this.wallpaper,
    this.startPosition,
    required this.callbackLoginSuccess,
  });

  @override
  // ignore: library_private_types_in_public_api
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // scalars
  final Lock _lock = Lock();
  bool _isLoading = true;
  bool _isLoginClicked = false;
  bool _isOtpSendClicked = false;
  bool _tc = true;
  ConfirmationResult? _confirmationResult;
  String _verificationId = '';

  // lists

  // controllers, listeners and focus nodes
  final TextEditingController _mobileNumberController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  @override
  initState() {
    super.initState();

    refresh();
  }

  @override
  dispose() {
    // clear all lists and maps

    // dispose all controllers and focus nodes
    _mobileNumberController.dispose();

    // listeners

    super.dispose();
  }

  Future<void> refresh() async {
    setState(() {
      _isLoading = true;
    });

    // access control

    await _lock.synchronized(() async {
      // your code here

      // read database and populate data

      // refresh all child widgets

      // listen for database events
    });

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _triggerVerificationWeb(context) async {
    FirebaseAuth auth = FirebaseAuth.instance;

    _confirmationResult = await auth.signInWithPhoneNumber(
      "+91${_mobileNumberController.text}",
    );

    _otpController.clear();
    Toaster().info('OTP sent');

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _triggerVerificationAndroid(BuildContext context) async {
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: "+91${_mobileNumberController.text}",
      verificationCompleted: (PhoneAuthCredential credential) async {
        try {
          UserCredential userCredential = await FirebaseAuth.instance
              .signInWithCredential(credential);
          await _otpConfirmed(userCredential);
        } catch (e) {
          Toaster().error('Error: $e');
          if (!mounted) return;
          setState(() {
            _isLoading = false;
          });
        }
      },
      verificationFailed: (FirebaseAuthException e) {
        Toaster().error('Verification failed: ${e.message}');
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
      },
      codeSent: (String verificationId, int? resendToken) {
        Toaster().info("OTP sent");

        _otpController.clear();
        _verificationId = verificationId;

        setState(() {
          _isLoading = false;
        });
      },
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  Future<void> _otpConfirmed(UserCredential userCredential) async {
    if (userCredential.user != null) {
      Toaster().info('Authentication successful');
      widget.callbackLoginSuccess();
      return;
    } else {
      Toaster().error('Authentication failed');
    }

    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _sendOtp() async {
    if (_mobileNumberController.text.length != 10) {
      Toaster().error('Mobile number is invalid');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      if (kIsWeb) {
        await _triggerVerificationWeb(context);
      } else {
        switch (defaultTargetPlatform) {
          case TargetPlatform.android:
            await _triggerVerificationAndroid(context);
            break;
          default:
            Toaster().error(
              'Authentication not supported for platform - $defaultTargetPlatform',
            );
        }
      }
    } catch (e) {
      Toaster().error('Error: $e');
    }
  }

  Future<void> _submitOtpAndroid(BuildContext context) async {
    PhoneAuthCredential phoneAuthCredential = PhoneAuthProvider.credential(
      verificationId: _verificationId,
      smsCode: _otpController.text,
    );

    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithCredential(phoneAuthCredential);
      await _otpConfirmed(userCredential);
    } catch (e) {
      Toaster().error('Error: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _submitOtpWeb(BuildContext context) async {
    if (_confirmationResult == null) {
      Toaster().error('Confirmation result is null');
      return;
    }

    try {
      UserCredential userCredential = await _confirmationResult!.confirm(
        _otpController.text,
      );
      await _otpConfirmed(userCredential);
    } catch (e) {
      Toaster().error('Error: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // background image
          if (widget.wallpaper != null)
            Positioned.fill(
              child: Image(
                image: widget.wallpaper!.image,
                fit: BoxFit.fill,
                alignment: widget.wallpaper!.alignment,
                repeat: widget.wallpaper!.repeat,
                centerSlice: widget.wallpaper!.centerSlice,
                matchTextDirection: widget.wallpaper!.matchTextDirection,
                gaplessPlayback: widget.wallpaper!.gaplessPlayback,
                filterQuality: widget.wallpaper!.filterQuality,
                color: widget.wallpaper!.color,
                colorBlendMode: widget.wallpaper!.colorBlendMode,
                semanticLabel: widget.wallpaper!.semanticLabel,
                excludeFromSemantics: widget.wallpaper!.excludeFromSemantics,
                isAntiAlias: widget.wallpaper!.isAntiAlias,
              ),
            ),

          Center(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // leave gap at the top
                  SizedBox(height: widget.startPosition),

                  // login button
                  if (!_isLoginClicked)
                    ElevatedButton(
                      onPressed:
                          () => setState(() {
                            _isLoginClicked = true;
                          }),
                      child: Text("Login"),
                    ),

                  // mobile number
                  if (_isLoginClicked && !_isOtpSendClicked)
                    SizedBox(
                      width: Const().minScreenWidth,
                      child: TextFormField(
                        controller: _mobileNumberController,
                        decoration: const InputDecoration(
                          labelText: 'Mobile number',
                          prefixText: '+91 ',
                        ),
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                      ),
                    ),

                  // OTP
                  if (_isLoginClicked && _isOtpSendClicked)
                    SizedBox(
                      width: Const().minScreenWidth,
                      child: TextFormField(
                        controller: _otpController,
                        decoration: const InputDecoration(
                          labelText: 'Enter OTP',
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                      ),
                    ),

                  // button row
                  SizedBox(height: 10),
                  if (_isLoginClicked)
                    SizedBox(
                      width: Const().minScreenWidth,
                      child: Row(
                        children: [
                          // cancel button
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isLoginClicked = false;
                                    _isOtpSendClicked = false;
                                  });
                                },
                                child: Text("Cancel"),
                              ),
                            ),
                          ),

                          // Send OTP button
                          if (_tc && !_isOtpSendClicked)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(left: 8.0),
                                child: ElevatedButton(
                                  onPressed: () async {
                                    setState(() {
                                      _isOtpSendClicked = true;
                                    });

                                    await _sendOtp();
                                  },
                                  child: Text("Send OTP"),
                                ),
                              ),
                            ),

                          // Submit OTP button
                          if (_tc && _isOtpSendClicked)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(left: 8.0),
                                child: ElevatedButton(
                                  onPressed: () {
                                    setState(() {
                                      _isOtpSendClicked = true;
                                    });

                                    if (_otpController.text.length != 6) {
                                      Toaster().error('OTP is invalid');
                                      return;
                                    }

                                    if (kIsWeb) {
                                      _submitOtpWeb(context);
                                    } else {
                                      switch (defaultTargetPlatform) {
                                        case TargetPlatform.android:
                                          _submitOtpAndroid(context);
                                          break;
                                        default:
                                          Toaster().error(
                                            'Authentication not supported for platform - $defaultTargetPlatform',
                                          );
                                      }
                                    }

                                    setState(() {
                                      _isLoading = true;
                                    });
                                  },
                                  child: Text("Submit"),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                  // terms and conditions
                  SizedBox(height: 10),
                  if (_isLoginClicked)
                    SizedBox(
                      width: Const().minScreenWidth,
                      child: Row(
                        children: [
                          Checkbox(
                            value: _tc,
                            onChanged: (bool? value) {
                              setState(() {
                                _tc = value!;
                              });
                            },
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => TermsAndConditions(
                                          title: "Terms & Conditions",
                                        ),
                                  ),
                                );
                              },
                              child: RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: 'Accept the ',
                                      style: TextStyle(color: Colors.black),
                                    ),
                                    TextSpan(
                                      text: 'terms and conditions',
                                      style: TextStyle(
                                        color: Colors.blue,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

          // circular progress indicator
          if (_isLoading) LoadingOverlay(),
        ],
      ),
    );
  }
}

class TermsAndConditions extends StatelessWidget {
  final String title;

  TermsAndConditions({super.key, required this.title});

  final List<String> _terms = [
    "You might receive an SMS message for verification and standard rates may apply.",
    "Phone numbers that you provide for authentication will be sent and stored by Google to improve spam and abuse prevention across Google services, including but not limited to Firebase.",
    "User details will be stored in app database. This information may be used by authorities to contact you later.",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListView.builder(
          itemCount: _terms.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4.0),
              child: Text("${index + 1}. ${_terms[index]}"),
            );
          },
        ),
      ),
    );
  }
}
