//
//  APIRoutes.swift
//  CoffeeNyam
//
//  Created by Zaitsev Vladislav on 18.03.2025.
//

import Foundation

struct APIRoutes {
    //https://coffeenyam.ru/brands/1e94d32f-d9e6-41ef-bcca-bcb32aab0172/menu
    let baseURL = URL(string: "https://coffeenyam.ru/")
    let socketURL = URL(string: "ws://coffeenyam.ru/")
    
    let socketURLString = "ws://coffeenyam.ru"
    
    // Потом вынести
    static let brandID: String = "1e94d32f-d9e6-41ef-bcca-bcb32aab0172" // 1e94d32f-d9e6-41ef-bcca-bcb32aab0172
    
    //let getTournirs: String = "/api/v1/tournaments"
    let login: String = "/api/v1/auth/login"
    let register: String = "/api/v1/auth/register"
    let getUserInfo: String = "/api/v1/users/<id>"
    
    // YES
    // MARK: Auth
    let sendPhoneNumber: String = "/auth/phone"
    let checkCode: String = "/auth/verefy"
    let refreshToken: String = "/auth/refresh" // немного криво обработано, в идеале вынести логаут в нетворк сервис и просто передавать критичный ли этот запрос
    
    // YES
    // MARK: Menu
    let getBrandsMenu: String = "/brands/<brandId>/menu"
    let getMenuItem: String = "/brands/<brandId>/items/<itemId>"
    
    // YES
    // MARK: Restaurants
    let getAllRestaurants: String = "/brands/<brandId>/restaurants"
    
    // MARK: Orders
    let makeOrder: String = "/orders"
    let getOrders: String = "/orders"
    let getOrder: String = "/orders/<orderId>"
    let supscribeToStatusOfOrder: String = "/ws?order_id=<orderId>"
    let supscribeToStatusOfPay: String = "/orders/<orderId>/pay"
    
    // YES
    // MARK: Profile
    let getProfile: String = "/profile"
    let patchProfile: String = "/profile"
    let deliteProfile: String = "/profile"
}


/*
 Таски:
  
 2. Поменять регулярку на номер телефона
  
 4. Прикрутить эндпоинты заказов
 
 5. Мб сделать нормальную историю заказов
 
 6. По хорошем отображать подробности заказа
 
 7. Написать несколько тестов (это значит местами улучшить архитектуру для лучшей тестируемости)
     7.1. Написать визуальные тесты, что всё отображается как надо
     7.2. Сделать снапшот тесты, чтобы проверять, что экран идеально соответствует
         7.3.1. Разнести вьюмодели по протоколам и привязать их ко вьюшкам через дженерики
         7.3.2. Написать тесты для этих протоколам
     7.4. В иделале написать пару XC тестов для проверки юзер сценариев
 
 8. Возможно имеет смысл сделать локальную загрузку профиля
 
 9. Также в идеале, сделать хорошую обработку ошибок при загрузки с нетворка, а не просто принт
     9.1. При не верном токене делать 1 раз рефреш и если 2-ой раз не получается выпинывать из аккаунта
  
 11. Постороить карту зависимотей проекта
 
 12. Если будет нечем занятся, можно прикрутить карты к корзине, чтобы определять место готовки(при доставке) не по гео, а по расстояниям до локаций
    12.1. Также можно открывать карту как модалку и выбирать там расстояние, но для этого нужно будет корзину и детали вынести в роут(или что-то ещё придумать)
 
 13. Созадть отдельный серсис аутеттификиции, который будет отвечать за логаут, если поменялась переменная, это переменную передавать нетворку и там обрабюатывать неправилность токена, и поэтому можно убрать 2-стороннюю связь
     Можно даже не обязательно сервис, можно просто создать переменную и а руте обрабатывать его изменения
 
 */


/*   ИЗМЕНЕНИЯ ДЛЯ ТЕСТОВ
 
 Тесты после изменений

 Формат: необходимое изменение — тест — какой это тест — зачем нужен

 1.

 Необходимое изменение: добавить DateProvider, UUIDProvider и инъекцию Calendar в CartViewModel или вынести сборку заказа в OrderBuilder.
 Тест: makeOrder_usesInjectedNowAndComputedReadyTime, resetInformation_usesInjectedDate, makeOrder_generatesDeterministicOrderMetadata.
 Какой это тест: unit.
 Зачем нужен: сейчас Date(), Calendar.current и UUID() делают проверку заказа неточной и потенциально flaky.

 2.

 Необходимое изменение: убрать опасные обращения addresses[0] из CartViewModel.makeOrder() и resetInformation(), вернуть throws, Result, либо безопасный guard.
 Тест: makeOrder_whenAddressesAreEmpty_returnsError, resetInformation_whenAddressesAreEmpty_doesNotCrash.
 Какой это тест: unit.
 Зачем нужен: сейчас там потенциальный крэш при пустом массиве адресов.

 3.

 Необходимое изменение: переписать MenuViewModel.loadMenu() с внутреннего Task {} на async-метод, например loadMenu() async.
 Тест: loadMenu_success_updatesPublishedState, loadMenu_failure_setsErrorAndStopsLoading.
 Какой это тест: unit.
 Зачем нужен: сейчас тестировать можно, но это шумно и хрупко; async-метод будет намного проще и надёжнее.

 4.

 Необходимое изменение: переписать MenuViewModel.getRealExtendentItem с completion на async-возврат.
 Тест: getRealExtendentItem_returnsMappedItem, getRealExtendentItem_propagatesFailure.
 Какой это тест: unit.
 Зачем нужен: completion-версия требует лишних ожиданий и хуже читается в тестах.

 5.

 Необходимое изменение: в MenuViewModel.loadMenu() убрать fallback categories1[0], если backend вернул пустые категории.
 Тест: loadMenu_whenCategoriesAreEmpty_handlesResponseSafely.
 Какой это тест: unit.
 Зачем нужен: сейчас там возможен крэш на пустом ответе.

 6.

 Необходимое изменение: переписать RegistrationViewModel.sendUser, checkCode, login, register в async/await API без completion и внутреннего Task {}.
 Тест: sendUser_returnsBoolForBackendResult, checkCode_returnsAuthResult, login_setsTokenAndUser, register_setsTokenAndUser.
 Какой это тест: unit.
 Зачем нужен: асинхронные тесты станут линейными и намного проще, без XCTestExpectation-шума.

 7.

 Необходимое изменение: вынести JWT decoding в отдельный JWTDecoderProtocol.
 Тест: loadUser_whenJWTDoesNotContainSub_handlesFailure, register_whenJWTSubIsInvalidUUID_handlesFailure.
 Какой это тест: unit.
 Зачем нужен: сейчас логика декодирования токена смешана с сетью и загрузкой пользователя.

 8.

 Необходимое изменение: в TokenViewModel.refreshToken() перейти на async API и/или вынести refresh в отдельный auth service.
 Тест: refreshToken_success_replacesStoredToken, refreshToken_failure_preservesCurrentToken, refreshToken_sameToken_doesNotRewrite.
 Какой это тест: unit.
 Зачем нужен: сейчас из-за Task {} тесты и логика обновления токена хуже контролируются.

 9.

 Необходимое изменение: скрыть реальный KeychainStore за протоколом, например KeychainStoreProtocol или TokenStoreProtocol.
 Тест: TokenViewModel_usesTokenStoreOnSaveReadDelete, TokenViewModel_refresh_updatesTokenStore.
 Какой это тест: unit.
 Зачем нужен: сейчас тесты TokenViewModel неизбежно трогают реальный keychain и становятся интеграционными.

 10.

 Необходимое изменение: сделать LocationService зависимым не от реального CLLocationManager, а от thin wrapper-протокола.
 Тест: requestCurrentLocation_usesCachedLocationWhenFresh, requestCurrentLocation_requestsAuthorizationWhenNotDetermined, requestCurrentLocation_returnsNilWhenDenied, didUpdateLocations_returnsLastLocation, didFailWithError_returnsNil.
 Какой это тест: unit.
 Зачем нужен: сейчас сервис жёстко прибит к системному менеджеру и почти не тестируется.

 11.

 Необходимое изменение: вынести state-логику CustomAsyncImage в отдельный loader/phase object и исправить текущую логику placeholder/error.
 Тест: loader_withValidURLAndSuccess_setsSuccessPhase, loader_withFailure_setsFailurePhase, loader_withInvalidURL_setsFailurePhase, placeholder_isShownOnlyUntilImageLoads.
 Какой это тест: unit.
 Зачем нужен: сейчас во View уже есть баг: при placeholder != nil ветка загрузки фактически обходится, а didFail у тебя расположен в недостижимой ветке.

 12.

 Необходимое изменение: добавить snapshot test infrastructure и сделать ключевые view принимать mock-friendly input без скрытых side effects.
 Тест: снепшоты для MenuItemTile, CartItem, CartView, OrderView, ProfileView, RegistrationCodeView, FixedPartOfHomeView.
 Какой это тест: snapshot.
 Зачем нужен: у тебя много UI-компонентов с состояниями, и снепшоты быстро ловят визуальные регрессии.

 13.

 Необходимое изменение: добавить accessibility identifiers на ключевые элементы и launch-time DI для моков.
 Тест: launch_showsRegistrationWhenUnauthenticated, launch_showsMainFlowWhenAuthenticated, addItemToCart_showsCartBadgeOrCartView, logout_returnsToRegistration, profileNavigation_opensProfileScreen.
 Какой это тест: UI test.
 Зачем нужен: без accessibility id и управляемого состояния запуска UI-тесты будут очень хрупкими.

 14.

 Необходимое изменение: в HomeView/root flow вынести auth state в отдельный AppState или SessionViewModel, а не читать его локально в onAppear.
 Тест: root_rendersRegistrationWhenSessionIsUnauthenticated, root_rendersHomeWhenSessionIsAuthenticated, logout_updatesRootFlow.
 Какой это тест: unit/UI.
 Зачем нужен: root-роутинг по auth-состоянию станет тестируемым без плясок с lifecycle onAppear.

 15.

 Необходимое изменение: перестать просто print(error) в MenuViewModel, RegistrationViewModel, ProfileViewModel, TokenViewModel, а публиковать errorState.
 Тест: loadMenu_failure_setsError, sendUser_failure_setsError, refreshToken_failure_setsErrorOrLogoutState.
 Какой это тест: unit.
 Зачем нужен: сейчас ошибки трудно проверять, и они теряются.

 16.

 Необходимое изменение: выделить AuthServiceProtocol или хотя бы отдельный endpoint layer для refresh/login/register.
 Тест: authService_login_mapsTokenDTO, authService_refresh_mapsRefreshResponse, registrationViewModel_usesAuthServiceCorrectly.
 Какой это тест: unit.
 Зачем нужен: текущая двусторонняя связь TokenViewModel <-> NetworkService работает, но усложняет изоляцию тестов.

 17.

 Необходимое изменение: сделать ProfileViewModel.loadUser() реальным и тестируемым методом, а не пустой заглушкой.
 Тест: loadUser_success_setsUser, loadUser_failure_setsError, loadUser_doesNotRefetchWhenUserAlreadyLoaded — если такое поведение останется.
 Какой это тест: unit.
 Зачем нужен: сейчас слой профиля покрыт только локальной логикой, а не реальной загрузкой.
 
 
 */
