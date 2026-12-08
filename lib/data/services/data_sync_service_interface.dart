import 'package:kk_thotix_norvex_lunaro/common/enums/data_source_enum.dart';
import 'package:kk_thotix_norvex_lunaro/data/model/api_response.dart';

abstract class DataSyncServiceInterface {
  Future<ApiResponseModel<T>> fetchData<T>(String uri, DataSourceEnum source);
}