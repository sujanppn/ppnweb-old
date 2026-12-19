(function (module) {
	module.controller('PlayerCreditCardCaptureByCoachCtrl', ['$scope', 'API', 'dialogService', 'alertService', 'localStorageService', 'CommonLookupService', '$compile', '$timeout',
		function ($scope, API, dialogService, alertService, localStorageService, CommonLookupService, $compile, $timeout) {


			//alert('CreditCardCaptureCtrlByCoach called');
			var _orgId = 0;
			if (localStorage._OrgId > 0 && localStorage._OrgId != undefined) {
				_orgId = localStorage._OrgId;
			}
			var _myUserId = localStorageService.userId;

			if (localStorage._UserType) {
				$scope._userType = localStorage._UserType;
			}

			var _selectedSportsId = 0;
			var _selectedPlayerUserId = 0;

			//if Coach
			var isCoach = false;
			if ($scope._userType === "Coach") {
				isCoach = true;
			}
			//if Coach

			$scope._ccInfo = null;
			$scope._ccInfoNew = {};
			var initCardDetail = function () {
				$scope._ccInfoNew = {
					"Id": 0,
					"CardType": "",
					"CardName": "",
					"CardNumber": "",
					"MaskedCreditCardNumber": "",
					"CardCvv2": "",
					"CardExpirationMonth": "",
					"CardExpirationYear": "",
					"UserId": "",
					"OrganizationId": _orgId,
					"BillingAddressId": ''
				};
			}

			//initCardDetail();
			var mapMonths = [
				{ Id: 1, Value: "January" },
				{ Id: 2, Value: "February" },
				{ Id: 3, Value: "March" },
				{ Id: 4, Value: "April" },
				{ Id: 5, Value: "May" },
				{ Id: 6, Value: "June" },
				{ Id: 7, Value: "July" },
				{ Id: 8, Value: "August" },
				{ Id: 9, Value: "September" },
				{ Id: 10, Value: "October" },
				{ Id: 11, Value: "November" },
				{ Id: 12, Value: "December" },
			];

			$scope._addNewCreditCard = function () {
				$scope._newAddress = {
					AddressId: 0,
					StreetNumber: '',
					StreetAddress: '',
					ApartmentSuite: '',
					City: '',
					StateProvince: '',
					ZipPostalCode: '',
					Country: '',
					AddressTypeId: '',
					AddressType: '',
					FirstName: "",
					LastName: "",
					PhoneNumber: "",
					Email: "",
					OrganizationId: 0,
					UserId: 0
				};
				getAddressList(true);
				initCardDetail();

				$scope._ccInfoNew.UserId = _selectedPlayerUserId;
				$scope._ccInfoNew.OrganizationId = _orgId;
				global.slideModalShow('#PlayerCreditCardAddByCoachSlider', '.page-header', 'S');
			}
			var callBackThis = null;

			$scope.$on('callCreditCardCaptureCtrlFun', function (event, data, callback) {
				callBackThis = callback;
				_selectedPlayerUserId = data.PlayerUserId;
				$scope._addNewCreditCard();
			});

			$scope._creditCardCapture = function () {

				if (!$("#tikCcinfoTermsAndPolicy").prop("checked")) {
					alertService.showDialog("Warning", "Please accept terms & policies to proceed.");
					return;
				}
				var saveObj = {
					Id: $scope._ccInfoNew.Id,
					CreditCardNumber: $scope._ccInfoNew.CardNumber,
					MaskedCreditCardNumber: "",
					CardCvv2: $scope._ccInfoNew.CardCvv2,
					CardType: $scope._ccInfoNew.CardType,
					CardName: $scope._ccInfoNew.CardName,
					CardExpirationMonth: $scope._ccInfoNew.CardExpirationMonth,
					CardExpirationYear: $scope._ccInfoNew.CardExpirationYear,
					UserId: _selectedPlayerUserId,
					OrganizationId: _orgId,
					BillingAddressId: $scope._ccInfoNew.BillingAddressId,
				};
				API.post("/License/CardNumberUpdate", JSON.stringify(saveObj)).then(function (data) {
					global.slideModalShow('#PlayerCreditCardAddByCoachSlider', '.page-header', 'S');
					if (callBackThis && callBackThis != null) {
						callBackThis();
					}
				});
			}


			$scope.PlayerCreditCardAddByCoachSliderCloseBtn = function () {
				global.slideModalShow('#PlayerCreditCardAddByCoachSlider', '.page-header', 'S');
				$('#PlayerCreditCardAddByCoachSlider.popupSlide').attr('size', '');
			}

			$scope.PlayerCreditCardAddByCoachSliderCompExp = function () {
				global.slideModalMinMax('#PlayerCreditCardAddByCoachSlider', '.page-header', 'S');
			}

			$scope.validYearLookupForCC = CommonLookupService.validYearLookupForCreditCard();

			//Address section
			$scope._newAddress = {
				AddressId: 0,
				StreetNumber: '',
				StreetAddress: '',
				ApartmentSuite: '',
				City: '',
				StateProvince: '',
				ZipPostalCode: '',
				Country: '',
				AddressTypeId: '',
				AddressType: '',
				FirstName: "",
				LastName: "",
				PhoneNumber: "",
				Email: "",
				OrganizationId: 0,
				UserId: 0
			};

			$scope.countryList = [];
			$scope.stateList = [];
			$scope.addressTypeList = [];
			$scope.addressList = [];

			var getCountryList = function () {
				API.get("/Values/GetCountry").then(function (data) {
					$scope.countryList = data;
					$scope._newAddress.Country = ($scope.countryList.length > 0) ? $scope.countryList[0].Id : '';
					$scope.onSelectedCountryChange($scope._newAddress.Country);
				});
			}

			$scope.onSelectedCountryChange = function (countryId) {
				if (!countryId) {
					return;
				}
				API.get("/Values/GetState/" + countryId).then(function (data) {
					$scope.stateList = data;
					$scope._newAddress.StateProvince = ($scope.stateList.length > 0) ? $scope.stateList[0].Id : '';
				});
			}

			var getAddressList = function (init) {

				url = "/Profile/GetBillingAddress?userId=" + _selectedPlayerUserId;

				API.get(url).then(function (data) {
					$scope.addressList = data.Data;
					$scope.addressList.push({ Id: -1, Value: "Add New Address" });
					if ($scope.addressList.length === 1) {
						getCountryList();
						getAddressTypeList();
						global.slideModalShow('#addressSlider', '.page-header', 'M');
					}
					if (init && $scope.addressList.length > 1) {
						$scope._ccInfoNew.BillingAddressId = $scope.addressList[0].Id;
					}
				});
			}

			var getAddressTypeList = function () {
				API.get("/Values/GetAddressType").then(function (data) {
					$scope.addressTypeList = data;
					var tempAddressId = global.getMatchedPropertyByProperty($scope.addressTypeList, 'Value', 'Billing', 'Id');
					$scope._newAddress.AddressTypeId = (tempAddressId) ? tempAddressId : '';
				});
			}

			$scope._saveAddress = function () {
				if ($scope._newAddress.PhoneNumber) {
					$scope._newAddress.PhoneNumber = global.removeSpecialCharsFromNumber($scope._newAddress.PhoneNumber);
				}

				$scope._newAddress.UserId = _selectedPlayerUserId;
				API.post("/Profile/SaveUserAddress", JSON.stringify($scope._newAddress)).then(function (data) {
					getAddressList(false);
					$scope._ccInfoNew.BillingAddressId = data.Data;
					global.slideModalShow('#addressSlider', '.page-header', 'M');
				});
			}

			$scope.onSelectedAddressChange = function () {
				if ($scope._ccInfoNew.BillingAddressId == -1) {
					getCountryList();
					getAddressTypeList();
					global.slideModalShow('#addressSlider', '.page-header', 'M');
				}
			}

			$scope.addressSliderCompExp = function () {
				global.slideModalMinMax('#addressSlider', '.page-header', 'M');
			}

			$scope.addressSliderCloseBtn = function () {
				$scope._ccInfoNew.BillingAddressId = "";
				global.slideModalShow('#addressSlider', '.page-header', 'M');
			}


			$scope.creditCardCaptureSliderCloseBtn = function () {
				$scope.PlayerCreditCardAddByCoachSliderCloseBtn();
			}

		}]);
})(angular.module('PlayerPublicProfileModule'));