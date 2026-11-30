import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/staff_detail_entities.dart';

class StaffListState<T> extends Equatable {
  const StaffListState({
    this.rows,
    this.loading = true,
    this.loadingMore = false,
    this.hasMore = false,
    this.error,
  });

  /// Null until the first page arrives.
  final List<T>? rows;
  final bool loading;
  final bool loadingMore;
  final bool hasMore;
  final String? error;

  @override
  List<Object?> get props => [rows, loading, loadingMore, hasMore, error];
}

/// A long, searched list read a page at a time (clients, occasions). What
/// is shown stays while it refreshes; "more" adds the next page under it.
class StaffListCubit<T> extends Cubit<StaffListState<T>> {
  StaffListCubit(this._read) : super(StaffListState<T>());

  final Future<Either<Failure, StaffRows<T>>> Function(StaffListQuery query) _read;
  String _search = '';
  int _page = 1;

  Future<void> load([String? search]) async {
    final query = _search = search ?? _search;
    emit(StaffListState<T>(rows: state.rows, hasMore: state.hasMore));
    final result = await _read(StaffListQuery(search: query));
    // A newer search was typed while this one was on its way.
    if (isClosed || query != _search) return;
    _page = 1;
    emit(result.fold(
      (failure) => StaffListState<T>(rows: state.rows, loading: false, hasMore: state.hasMore, error: failure.message ?? ''),
      (page) => StaffListState<T>(rows: page.rows, loading: false, hasMore: page.hasMore),
    ));
  }

  Future<void> more() async {
    final shown = state.rows;
    if (shown == null || !state.hasMore || state.loadingMore || state.loading) return;
    final query = _search;
    emit(StaffListState<T>(rows: shown, loading: false, loadingMore: true, hasMore: true));
    final result = await _read(StaffListQuery(search: query, page: _page + 1));
    if (isClosed || query != _search) return;
    emit(result.fold(
      // The rows stay; the button is there to try again.
      (failure) => StaffListState<T>(rows: shown, loading: false, hasMore: true, error: failure.message ?? ''),
      (page) {
        _page++;
        return StaffListState<T>(rows: [...shown, ...page.rows], loading: false, hasMore: page.hasMore);
      },
    ));
  }
}
