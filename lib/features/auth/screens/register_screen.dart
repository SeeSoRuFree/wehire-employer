import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/address_parser.dart';
import '../../../core/services/business_info_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _businessNumberController = TextEditingController();
  bool _isLoading = false;
  bool _isBusinessInfoLoaded = false;

  // 더미 사업장 정보
  String _businessName = '';
  String _businessAddress = '';
  String _representativeName = '';
  String? _extractedRegion;

  void _fetchBusinessInfo() {
    if (_businessNumberController.text.length >= 10) {
      setState(() {
        _isLoading = true;
      });

      // 더미 API 시뮬레이션
      Future.delayed(const Duration(seconds: 1), () {
        setState(() {
          _isLoading = false;
          _isBusinessInfoLoaded = true;
          _businessName = '서울 스마일 치과의원';
          _businessAddress = '서울특별시 강남구 테헤란로 123';
          _representativeName = '김원장';

          // 주소에서 지역 추출
          _extractedRegion = AddressParser.parseRegion(_businessAddress);
        });
      });
    }
  }

  void _handleRegister() {
    if (_formKey.currentState!.validate() && _isBusinessInfoLoaded) {
      // 추출된 지역 정보 저장
      if (_extractedRegion != null) {
        BusinessInfoService.instance.saveBusinessRegion(_extractedRegion!);
      }

      // 회원가입 완료 후 매칭 화면으로 이동
      context.go('/matching');
    }
  }

  @override
  void dispose() {
    _businessNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),

                  // Logo & Title
                  Center(
                    child: Column(
                      children: [
                        // WeHire 로고 (텍스트로 대체)
                        ShaderMask(
                          shaderCallback: (bounds) =>
                              AppColors.primaryGradient.createShader(bounds),
                          child: const Text(
                            'WeHire',
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '구인자 회원가입',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 48),

                  // 사업자 번호 입력
                  Text(
                    '사업자 등록번호',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _businessNumberController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: '000-00-00000',
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '사업자 등록번호를 입력해주세요';
                            }
                            return null;
                          },
                          onChanged: (value) {
                            if (value.length >= 10 && !_isBusinessInfoLoaded) {
                              _fetchBusinessInfo();
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _fetchBusinessInfo,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            minimumSize: const Size(80, 56),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('조회'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // 사업장 정보 표시 (자동 채움)
                  if (_isBusinessInfoLoaded) ...[
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.aquaMint,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: AppColors.aquaMint,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '사업장 정보 확인됨',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(color: AppColors.aquaMint),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildInfoRow('상호명', _businessName),
                          const SizedBox(height: 12),
                          _buildInfoRow('주소', _businessAddress),
                          const SizedBox(height: 12),
                          _buildInfoRow('대표자', _representativeName),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // 추가 정보 입력
                  Text(
                    '담당자 연락처',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      hintText: '010-0000-0000',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return '연락처를 입력해주세요';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  Text(
                    '담당자 이메일',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'email@example.com',
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return '이메일을 입력해주세요';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 40),

                  // 회원가입 버튼
                  GradientButton(
                    text: '회원가입 완료',
                    onPressed: _isBusinessInfoLoaded ? _handleRegister : null,
                  ),

                  const SizedBox(height: 16),

                  // 로그인 링크
                  Center(
                    child: TextButton(
                      onPressed: () {
                        // TODO: 로그인 화면으로 이동
                      },
                      child: const Text('이미 계정이 있으신가요? 로그인'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
      ],
    );
  }
}
