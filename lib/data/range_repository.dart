import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:neod_assi/core/api_constants.dart';
import 'package:neod_assi/core/app_exception.dart';
import 'package:neod_assi/env/env.dart';
import 'package:neod_assi/models/range_section_model.dart';

class RangeRepository {
  Future<List<RangeSectionModel>> getRangeSections() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.getRangeSections}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${Env.appBearerToken}',
        },
      );

      if (response.statusCode != 200) {
        throw AppException(
          'Server returned status ${response.statusCode}',
          ExceptionType.server,
        );
      }

      return rangeSectionModelFromJson(response.body);
    } on SocketException catch (e) {
      throw AppException('No internet connection', ExceptionType.network,
          cause: e);
    } on FormatException catch (e) {
      throw AppException('Data parsing failed', ExceptionType.parsing,
          cause: e);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException('Unknown error occurred', ExceptionType.unknown,
          cause: e);
    }
  }
}
