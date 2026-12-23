// Testler için bellekte çalışan Firebase. Gerçek veritabanına hiç bağlanmaz.
// ignore_for_file: depend_on_referenced_packages, implementation_imports
import 'dart:async';

import 'package:cloud_firestore_platform_interface/cloud_firestore_platform_interface.dart';
import 'package:cloud_firestore_platform_interface/src/method_channel/method_channel_field_value.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:firebase_core_platform_interface/firebase_core_platform_interface.dart';

typedef Belge = Map<String, dynamic>;

// Firebase'in yerine sahtesini koyar; uygulama kodu değişmeden çalışır
SahteFirestore sahteFirebaseKur() {
  FirebasePlatform.instance = _SahteCekirdek();
  FirebaseAuthPlatform.instance = _SahteOturum();
  final depo = SahteFirestore();
  FirebaseFirestorePlatform.instance = depo;
  return depo;
}

class _SahteCekirdek extends FirebasePlatform {
  final _app = FirebaseAppPlatform(
    defaultFirebaseAppName,
    const FirebaseOptions(apiKey: 'sahte', appId: 'sahte', messagingSenderId: 'sahte', projectId: 'sahte'),
  );

  @override
  List<FirebaseAppPlatform> get apps => [_app];
  @override
  FirebaseAppPlatform app([String name = defaultFirebaseAppName]) => _app;
  @override
  Future<FirebaseAppPlatform> initializeApp({String? name, FirebaseOptions? options}) async => _app;
}

class _SahteOturum extends FirebaseAuthPlatform {
  @override
  FirebaseAuthPlatform delegateFor({required FirebaseApp app}) => this;
  @override
  FirebaseAuthPlatform setInitialValues({InternalUserDetails? currentUser, String? languageCode}) => this;
  @override
  UserPlatform? get currentUser => null;
}

class SahteFirestore extends FirebaseFirestorePlatform {
  final Map<String, Map<String, Belge>> _tablolar = {}; // koleksiyon -> id -> belge
  final _degisti = StreamController<String>.broadcast(sync: true);
  int _sonId = 0;

  Map<String, Belge> tablo(String ad) => _tablolar.putIfAbsent(ad, () => {});

  // Veritabanını boşaltır; dinleyiciler de boş listeyi görür
  void temizle() {
    final adlar = _tablolar.keys.toList();
    _tablolar.clear();
    adlar.forEach(_degisti.add);
  }

  // Başka bir telefonun yaptığı değişiklik gibi dinleyicileri uyarır
  void yenile(String koleksiyon) => _degisti.add(koleksiyon);

  void _uygula(Iterable<void Function()> yazmalar, Set<String> koleksiyonlar) {
    for (final y in yazmalar) {
      y();
    }
    koleksiyonlar.forEach(_degisti.add);
  }

  void _yaz(String yol, Belge veri) {
    final [koleksiyon, id] = yol.split('/');
    tablo(koleksiyon)[id] = _kopya(veri) as Belge;
  }

  void _guncelle(String yol, Map<FieldPath, dynamic> veri) {
    final [koleksiyon, id] = yol.split('/');
    final belge = tablo(koleksiyon)[id];
    if (belge == null) throw FirebaseException(plugin: 'cloud_firestore', code: 'not-found');
    veri.forEach((alan, v) {
      final ad = alan.components.single;
      if (v is! MethodChannelFieldValue) {
        belge[ad] = _kopya(v);
        return;
      }
      switch (v.type) {
        case FieldValueType.incrementDouble || FieldValueType.incrementInteger:
          belge[ad] = (belge[ad] as num? ?? 0) + (v.value as num);
        case FieldValueType.arrayUnion:
          final liste = List<dynamic>.of(belge[ad] ?? []);
          belge[ad] = [...liste, ...(v.value as List).where((x) => !liste.contains(x))];
        case FieldValueType.delete:
          belge.remove(ad);
        default:
          throw UnimplementedError('${v.type}');
      }
    });
  }

  static dynamic _kopya(dynamic v) => switch (v) {
        Map() => <String, dynamic>{for (final e in v.entries) '${e.key}': _kopya(e.value)},
        List() => [for (final x in v) _kopya(x)],
        _ => v,
      };

  QuerySnapshotPlatform _goruntu(String ad) => QuerySnapshotPlatform(
        [
          for (final e in tablo(ad).entries)
            DocumentSnapshotPlatform(this, '$ad/${e.key}', _kopya(e.value) as Belge,
                InternalSnapshotMetadata(hasPendingWrites: false, isFromCache: false)),
        ],
        const [],
        SnapshotMetadataPlatform(false, false),
      );

  @override
  FirebaseFirestorePlatform delegateFor({required FirebaseApp app, required String databaseId}) => this;
  @override
  CollectionReferencePlatform collection(String collectionPath) => _Koleksiyon(this, collectionPath);
  @override
  DocumentReferencePlatform doc(String documentPath) => _BelgeRef(this, documentPath);
  @override
  WriteBatchPlatform batch() => _Toplu(this);
}

class _Koleksiyon extends CollectionReferencePlatform {
  final SahteFirestore depo;
  _Koleksiyon(this.depo, String path) : super(depo, path);

  @override
  DocumentReferencePlatform doc([String? path]) => _BelgeRef(depo, '${this.path}/${path ?? 'yeni${++depo._sonId}'}');

  @override
  Stream<QuerySnapshotPlatform> snapshots({
    bool includeMetadataChanges = false,
    required ListenSource listenSource,
  }) {
    late final StreamController<QuerySnapshotPlatform> c;
    StreamSubscription<String>? abonelik;
    c = StreamController(
      onListen: () {
        c.add(depo._goruntu(path));
        abonelik = depo._degisti.stream.where((k) => k == path).listen((_) => c.add(depo._goruntu(path)));
      },
      onCancel: () => abonelik?.cancel(),
    );
    return c.stream;
  }
}

class _BelgeRef extends DocumentReferencePlatform {
  final SahteFirestore depo;
  _BelgeRef(this.depo, String path) : super(depo, path);

  String get _tablo => path.split('/').first;

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async =>
      depo._uygula([() => depo._yaz(path, data)], {_tablo});
  @override
  Future<void> update(Map<FieldPath, dynamic> data) async =>
      depo._uygula([() => depo._guncelle(path, data)], {_tablo});
  @override
  Future<void> delete() async => depo._uygula([() => depo.tablo(_tablo).remove(id)], {_tablo});
}

class _Toplu extends WriteBatchPlatform {
  final SahteFirestore depo;
  final List<void Function()> _yazmalar = [];
  final Set<String> _tablolar = {};
  _Toplu(this.depo);

  @override
  void set(String documentPath, Map<String, dynamic> data, [SetOptions? options]) {
    _tablolar.add(documentPath.split('/').first);
    _yazmalar.add(() => depo._yaz(documentPath, data));
  }

  @override
  void update(String documentPath, Map<FieldPath, dynamic> data) {
    _tablolar.add(documentPath.split('/').first);
    _yazmalar.add(() => depo._guncelle(documentPath, data));
  }

  @override
  Future<void> commit() async => depo._uygula(_yazmalar, _tablolar);
}
