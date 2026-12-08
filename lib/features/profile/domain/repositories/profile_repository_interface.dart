import 'dart:io';

import 'package:kk_thotix_norvex_lunaro/features/profile/domain/models/profile_model.dart';
import 'package:kk_thotix_norvex_lunaro/interface/repo_interface.dart';

abstract class ProfileRepositoryInterface implements RepositoryInterface{

  Future<dynamic> getProfileInfo();
  Future<dynamic> updateProfile(ProfileModel userInfoModel, String pass, File? file, String token);
}