
import 'package:kk_thotix_norvex_lunaro/features/address/domain/models/address_model.dart';
import 'package:kk_thotix_norvex_lunaro/features/address/domain/models/label_model.dart';
import 'package:kk_thotix_norvex_lunaro/interface/repo_interface.dart';

abstract class AddressRepoInterface<T> implements RepositoryInterface<AddressModel>{

  List<LabelAsModel> getAddressType();

  Future<dynamic> getDeliveryRestrictedCountryList();

  Future<dynamic> getDeliveryRestrictedZipList();

  Future<dynamic> getDeliveryRestrictedZipBySearch(String zipcode);

  Future<dynamic> getDeliveryRestrictedCountryBySearch(String country);


}