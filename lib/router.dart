import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'data/account.dart';
import 'data/version.dart';
import 'logic/dates.dart';
import 'logic/equipment.dart';
import 'logic/expenses.dart';
import 'logic/payments.dart';
import 'logic/payroll.dart';
import 'logic/period.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/reset_password_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/charges/charge_form_screen.dart';
import 'screens/charges/charge_week_screen.dart';
import 'screens/charges/charges_screen.dart';
import 'screens/contacts/contact_card_screen.dart';
import 'screens/contacts/contact_form_screen.dart';
import 'screens/contacts/contacts_screen.dart';
import 'screens/employees/employee_card_screen.dart';
import 'screens/employees/employee_form_screen.dart';
import 'screens/employees/employees_screen.dart';
import 'screens/equipment/equipment_card_screen.dart';
import 'screens/equipment/equipment_form_screen.dart';
import 'screens/equipment/equipment_list_screen.dart';
import 'screens/expenses/expense_form_screen.dart';
import 'screens/expenses/expenses_screen.dart';
import 'screens/repairs/repair_card_screen.dart';
import 'screens/repairs/repair_form_screen.dart';
import 'screens/repairs/repairs_screen.dart';
import 'screens/money/debts_screen.dart';
import 'screens/money/money_screen.dart';
import 'screens/money/payment_form_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/more_screen.dart';
import 'screens/orders/order_card_screen.dart';
import 'screens/orders/order_form_screen.dart';
import 'screens/orders/orders_screen.dart';
import 'screens/payroll/timesheet_screen.dart';
import 'screens/settings/members_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/setup_screen.dart';
import 'screens/shell.dart';
import 'screens/showcase_screen.dart';
import 'screens/status_screens.dart';
import 'screens/work/work_entry_form_screen.dart';
import 'screens/work/work_screen.dart';

class _RouterRefresh extends ChangeNotifier {
  void notify() => notifyListeners();
}

final _rootKey = GlobalKey<NavigatorState>();

const _statusRoutes = ['/loading', '/failed', '/update'];

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh();
  ref.listen(accountProvider, (_, _) => refresh.notify());
  ref.listen(versionSupportedProvider, (_, _) => refresh.notify());
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    navigatorKey: _rootKey,
    initialLocation: '/home',
    refreshListenable: refresh,
    // The same transitions as account.global.ts of the web cabinet, plus the version check.
    redirect: (context, state) {
      final version = ref.read(versionSupportedProvider);
      final account = ref.read(accountProvider);
      final path = state.matchedLocation;
      if (version.value == false) {
        return path == '/update' ? null : '/update';
      }
      if (version.isLoading || (account.isLoading && !account.hasValue)) {
        return path == '/loading' ? null : '/loading';
      }
      if (account.hasError && !account.hasValue) {
        return path == '/failed' ? null : '/failed';
      }
      final current = account.value;
      final isGuestRoute = path.startsWith('/auth');
      if (current == null) {
        return isGuestRoute ? null : '/auth/login';
      }
      if (current.company == null) {
        return path == '/setup' ? null : '/setup';
      }
      if (isGuestRoute || path == '/setup' || _statusRoutes.contains(path)) {
        return '/home';
      }
      if (path == '/more/members' && !current.isOwner) {
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/loading', pageBuilder: (context, state) => const NoTransitionPage(child: LoadingScreen())),
      GoRoute(path: '/failed', pageBuilder: (context, state) => const NoTransitionPage(child: AccountFailedScreen())),
      GoRoute(path: '/update', pageBuilder: (context, state) => const NoTransitionPage(child: UpdateScreen())),
      GoRoute(path: '/auth/login', pageBuilder: (context, state) => const NoTransitionPage(child: LoginScreen())),
      GoRoute(path: '/auth/signup', pageBuilder: (context, state) => const NoTransitionPage(child: SignupScreen())),
      GoRoute(path: '/auth/reset-password', pageBuilder: (context, state) => const NoTransitionPage(child: ResetPasswordScreen())),
      GoRoute(path: '/setup', pageBuilder: (context, state) => const NoTransitionPage(child: SetupScreen())),
      if (kDebugMode) GoRoute(path: '/showcase', parentNavigatorKey: _rootKey, builder: (context, state) => const ShowcaseScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (context, state) => const HomeScreen())]),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/work',
                builder: (context, state) => const WorkScreen(),
                routes: [
                  // Entry screens cover the bottom bar: the save bar takes its place.
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: _rootKey,
                    builder: (context, state) {
                      final query = state.uri.queryParameters;
                      return WorkEntryFormScreen(
                        initialDate: isIsoDate(query['date']) ? query['date'] : null,
                        initialEquipmentId: query['equipment'],
                        initialOrderId: query['order'],
                      );
                    },
                  ),
                  GoRoute(
                    path: 'entry/:id',
                    parentNavigatorKey: _rootKey,
                    builder: (context, state) => WorkEntryEditScreen(entryId: state.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/expenses',
                builder: (context, state) => const ExpensesScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: _rootKey,
                    builder: (context, state) {
                      final query = state.uri.queryParameters;
                      return ExpenseFormScreen(
                        initialDate: isIsoDate(query['date']) ? query['date'] : null,
                        initialEquipmentId: query['equipment'],
                        initialRepairId: query['repair'],
                        initialContactId: query['contact'],
                      );
                    },
                  ),
                  GoRoute(
                    path: 'entry/:id',
                    parentNavigatorKey: _rootKey,
                    builder: (context, state) => ExpenseEditScreen(expenseId: state.pathParameters['id']!),
                  ),
                  GoRoute(
                    path: 'repairs',
                    builder: (context, state) => const RepairsScreen(),
                    routes: [
                      GoRoute(
                        path: 'new',
                        parentNavigatorKey: _rootKey,
                        builder: (context, state) => RepairFormScreen(initialEquipmentId: state.uri.queryParameters['equipment']),
                      ),
                      GoRoute(
                        path: ':id',
                        builder: (context, state) => RepairCardScreen(repairId: state.pathParameters['id']!),
                        routes: [
                          GoRoute(
                            path: 'edit',
                            parentNavigatorKey: _rootKey,
                            // The card passes the repair it shows; without it there is nothing to edit.
                            redirect: (context, state) => state.extra is Repair ? null : '/expenses/repairs/${state.pathParameters['id']}',
                            builder: (context, state) => RepairFormScreen(repair: state.extra! as Repair),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/money',
                builder: (context, state) => const MoneyScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: _rootKey,
                    builder: (context, state) {
                      final query = state.uri.queryParameters;
                      final amountMinor = int.tryParse(query['amount'] ?? '');
                      return PaymentFormScreen(
                        initialDirection: query['direction'] == paymentOut ? paymentOut : paymentIn,
                        initialContactId: query['contact'],
                        initialExpenseId: query['expense'],
                        initialEmployeeId: query['employee'],
                        initialOrderId: query['order'],
                        initialAmountMinor: amountMinor != null && amountMinor > 0 ? amountMinor : null,
                      );
                    },
                  ),
                  GoRoute(
                    path: 'entry/:id',
                    parentNavigatorKey: _rootKey,
                    builder: (context, state) => PaymentEditScreen(paymentId: state.pathParameters['id']!),
                  ),
                  GoRoute(
                    path: 'debts',
                    builder: (context, state) {
                      final onDate = state.uri.queryParameters['on'];
                      return DebtsScreen(onDate: isIsoDate(onDate) ? onDate : null);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                builder: (context, state) => const MoreScreen(),
                routes: [
                  GoRoute(
                    path: 'equipment',
                    builder: (context, state) => const EquipmentListScreen(),
                    routes: [
                      GoRoute(path: 'new', parentNavigatorKey: _rootKey, builder: (context, state) => const EquipmentFormScreen()),
                      GoRoute(
                        path: ':id',
                        builder: (context, state) {
                          final query = state.uri.queryParameters;
                          return EquipmentCardScreen(
                            machineId: state.pathParameters['id']!,
                            initialMode: query['period'] == PeriodMode.month.name ? PeriodMode.month : PeriodMode.week,
                            initialAnchor: isIsoDate(query['from']) ? query['from'] : null,
                          );
                        },
                        routes: [
                          GoRoute(
                            path: 'edit',
                            parentNavigatorKey: _rootKey,
                            // The card passes the machine it shows; without it there is nothing to edit.
                            redirect: (context, state) => state.extra is Equipment ? null : '/more/equipment/${state.pathParameters['id']}',
                            builder: (context, state) => EquipmentFormScreen(machine: state.extra! as Equipment),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'contacts',
                    builder: (context, state) => const ContactsScreen(),
                    routes: [
                      GoRoute(path: 'new', parentNavigatorKey: _rootKey, builder: (context, state) => const ContactFormScreen()),
                      GoRoute(
                        path: ':id',
                        builder: (context, state) => ContactCardScreen(contactId: state.pathParameters['id']!),
                        routes: [
                          GoRoute(
                            path: 'edit',
                            parentNavigatorKey: _rootKey,
                            // The card passes the contact it shows; without it there is nothing to edit.
                            redirect: (context, state) => state.extra is Contact ? null : '/more/contacts/${state.pathParameters['id']}',
                            builder: (context, state) => ContactFormScreen(contact: state.extra! as Contact),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'payroll',
                    builder: (context, state) {
                      final query = state.uri.queryParameters;
                      return TimesheetScreen(
                        week: isIsoDate(query['week']) ? query['week'] : null,
                        employeeId: query['employee'],
                        day: isIsoDate(query['day']) ? query['day'] : null,
                      );
                    },
                  ),
                  GoRoute(
                    path: 'employees',
                    builder: (context, state) => const EmployeesScreen(),
                    routes: [
                      GoRoute(path: 'new', parentNavigatorKey: _rootKey, builder: (context, state) => const EmployeeFormScreen()),
                      GoRoute(
                        path: ':id',
                        builder: (context, state) => EmployeeCardScreen(employeeId: state.pathParameters['id']!),
                        routes: [
                          GoRoute(
                            path: 'edit',
                            parentNavigatorKey: _rootKey,
                            redirect: (context, state) => state.extra is Employee ? null : '/more/employees/${state.pathParameters['id']}',
                            builder: (context, state) => EmployeeFormScreen(employee: state.extra! as Employee),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'orders',
                    builder: (context, state) => const OrdersScreen(),
                    routes: [
                      GoRoute(
                        path: 'new',
                        parentNavigatorKey: _rootKey,
                        builder: (context, state) => OrderFormScreen(initialContactId: state.uri.queryParameters['contact']),
                      ),
                      GoRoute(
                        path: ':id',
                        builder: (context, state) => OrderCardScreen(orderId: state.pathParameters['id']!),
                        routes: [
                          GoRoute(
                            path: 'edit',
                            parentNavigatorKey: _rootKey,
                            redirect: (context, state) => state.extra is OrderEdit ? null : '/more/orders/${state.pathParameters['id']}',
                            builder: (context, state) => OrderFormScreen(edit: state.extra! as OrderEdit),
                          ),
                        ],
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'charges',
                    builder: (context, state) => const ChargesScreen(),
                    routes: [
                      GoRoute(
                        path: 'new',
                        parentNavigatorKey: _rootKey,
                        builder: (context, state) {
                          final query = state.uri.queryParameters;
                          return ChargeNewScreen(
                            orderId: query['order'],
                            equipmentId: query['equipment'],
                            from: isIsoDate(query['from']) ? query['from'] : null,
                            to: isIsoDate(query['to']) ? query['to'] : null,
                          );
                        },
                      ),
                      GoRoute(
                        path: 'entry/:id',
                        parentNavigatorKey: _rootKey,
                        builder: (context, state) => ChargeEditScreen(chargeId: state.pathParameters['id']!),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'charges-week',
                    builder: (context, state) {
                      final week = state.uri.queryParameters['week'];
                      return ChargeWeekScreen(week: isIsoDate(week) ? week : null);
                    },
                  ),
                  GoRoute(path: 'members', builder: (context, state) => const MembersScreen()),
                  GoRoute(path: 'settings', parentNavigatorKey: _rootKey, builder: (context, state) => const SettingsScreen()),
                  // An address of the web cabinet with no screen here leads back to the menu.
                  GoRoute(path: ':section', redirect: (context, state) => '/more'),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  router.routerDelegate.addListener(() => ref.read(accountProvider.notifier).refreshIfStale());
  ref.onDispose(router.dispose);
  return router;
});
