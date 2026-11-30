import 'package:equatable/equatable.dart';

/// How the client knows someone: family, friend, colleague…
class GroupRelation extends Equatable {
  const GroupRelation({required this.id, this.nameAr, this.nameEn});

  final int id;
  final String? nameAr;
  final String? nameEn;

  String name({required bool arabic}) => (arabic ? nameAr ?? nameEn : nameEn ?? nameAr) ?? '';

  @override
  List<Object?> get props => [id, nameAr, nameEn];
}

/// Someone in a group, named the way this client knows them.
class GroupGuest extends Equatable {
  const GroupGuest({required this.name, this.id, this.phone, this.relationId, this.note});

  /// Null for someone typed here and not saved yet.
  final int? id;
  final String name;
  final String? phone;

  /// Both belong to this group only: the same person may be "family" here
  /// and "colleague" in another group.
  final int? relationId;
  final String? note;

  GroupGuest withDetails({int? relationId, String? note}) =>
      GroupGuest(id: id, name: name, phone: phone, relationId: relationId, note: note);

  @override
  List<Object?> get props => [id, name, phone, relationId, note];
}

/// People the client invites again and again (family, colleagues), saved once.
class GuestGroup extends Equatable {
  const GuestGroup({
    required this.id,
    required this.name,
    this.guestsCount = 0,
    this.guests = const [],
    this.relations = const [],
    this.pending = false,
  });

  final int id;
  final String name;
  final int guestsCount;

  /// Filled when the group is opened; empty in the list of groups.
  final List<GroupGuest> guests;

  /// What "relation" can be (comes with an opened group).
  final List<GroupRelation> relations;

  /// Created with no connection: it is saved when the connection returns,
  /// and cannot be opened before.
  final bool pending;

  GroupRelation? relationOf(GroupGuest guest) {
    for (final relation in relations) {
      if (relation.id == guest.relationId) return relation;
    }
    return null;
  }

  GuestGroup copyWith({String? name, List<GroupGuest>? guests}) => GuestGroup(
        id: id,
        name: name ?? this.name,
        guestsCount: guests?.length ?? guestsCount,
        guests: guests ?? this.guests,
        relations: relations,
        pending: pending,
      );

  @override
  List<Object?> get props => [id, name, guestsCount, guests, relations, pending];
}

class GuestGroupsOverview extends Equatable {
  const GuestGroupsOverview({this.groups = const [], this.totalGuests = 0});

  final List<GuestGroup> groups;

  /// Everyone in the client's guest book, in a group or not.
  final int totalGuests;

  @override
  List<Object?> get props => [groups, totalGuests];
}
