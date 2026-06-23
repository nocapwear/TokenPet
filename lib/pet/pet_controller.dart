import 'package:flutter/foundation.dart';
import '../core/event/app_event.dart';
import '../core/event/event_bus.dart';
import 'behavior/intent.dart';
import 'behavior/behavior_engine.dart';

/// 桌宠全局控制器 — EventBus → BehaviorEngine
///
/// 外部模块：EventBus.publish(...)
/// BehaviorEngine：react(PetIntent)
class PetController extends ChangeNotifier {
  static final PetController instance = PetController._();

  final BehaviorEngine _engine = BehaviorEngine.instance;
  bool _online = true;

  PetController._() {
    _setupSubscriptions();
  }

  bool get isOnline => _online;

  void _setupSubscriptions() {
    final bus = EventBus.instance;

    bus.subscribe<TokenUpdatedEvent>(this, (_) => _engine.react(PetIntent.praise));
    bus.subscribe<BudgetWarningEvent>(this, (_) => _engine.react(PetIntent.warning));
    bus.subscribe<ProviderOfflineEvent>(this, (_) => _engine.react(PetIntent.error));
    bus.subscribe<ProviderOnlineEvent>(this, (_) => _engine.react(PetIntent.greet));
    bus.subscribe<PetClickedEvent>(this, (_) => _engine.react(PetIntent.greet));
    bus.subscribe<WindowActivatedEvent>(this, (_) => _engine.react(PetIntent.idle));
    bus.subscribe<WindowHiddenEvent>(this, (_) => _engine.react(PetIntent.sleep));
  }

  void setOnline() { _online = true; notifyListeners(); }
  void setOffline() { _online = false; notifyListeners(); }

  @override
  void dispose() {
    EventBus.instance.unsubscribe(this);
    super.dispose();
  }
}
