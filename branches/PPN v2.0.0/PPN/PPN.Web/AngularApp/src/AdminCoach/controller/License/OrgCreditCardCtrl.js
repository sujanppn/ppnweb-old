(function (module) {
	module.controller('OrgCreditCardCtrl', ['$scope', 'API', '$compile', '$location', '$timeout', 'CommonLookupService',
		function ($scope, API, $compile, $location, $timeout, CommonLookupService) {

			var _orgId = 0;
			if (localStorage._OrgId && localStorage._OrgId !== '0') {
				_orgId = parseInt(localStorage._OrgId);
			}

			$scope.cc = {};

			var init = function () {
				$scope.cc = {
					CreditCardNumber: "",
					CardExpirationMonth: "",
					CardExpirationYear: "",
					CardName: "",
					CardCvv2: "",
					TotalAmount: localStorage['_TotalDueBalance'],
					OrganizationId: _orgId,
					BillingAddressId: ""
				};
			}

			$timeout(function () {
				init();
			}, 1000);

			$scope.isCreditCardNumberValid = false;

			$scope.creditCardPayment = function () {

				if (confirm("Do you want to proceed with the payment?")) {
					var saveObj = {
						OrganizationId: _orgId,
						TotalAmount: ($scope.cc.TotalAmount > 0) ? $scope.cc.TotalAmount : 0,
						Remarks: "",
						PaymentMethodSystemName: "",
						CardType: "",
						CardName: $scope.cc.CardName,
						BillingAddressId: $scope.cc.BillingAddressId,
						CreditCardNumber: ($scope.isCreditCardNumberValid) ? $scope.cc.CreditCardNumber : "",
						CardCvv2: $scope.cc.CardCvv2,
						CardExpirationMonth: $scope.cc.CardExpirationMonth,
						CardExpirationYear: $scope.cc.CardExpirationYear
					};

					API.post("/License/BillPaymentUpdate", JSON.stringify(saveObj)).then(function (data) {
						alert("Thank you for your payment.");
						global.slideModalShow('#creditCardInfoSlider', '.page-header', 'S');
						init();
						setTimeout(function () { location.reload(); }, 500);
					});
				}

			}

			$scope.onSelectedAddressChange = function () {
				if ($scope.cc.BillingAddressId == -1) {
					global.slideModalShow('#addressSlider', '.page-header', 'M');
				}
			}

			$scope.creditCardInfoSliderCompExp = function () {
				global.slideModalMinMax('#creditCardInfoSlider', '.page-header', 'S');
			}

			$scope.creditCardInfoSliderCloseBtn = function () {
				global.slideModalShow('#creditCardInfoSlider', '.page-header', 'S');
			}
			global.sliderResize();

			$scope.addressSliderCompExp = function () {
				global.slideModalMinMax('#addressSlider', '.page-header', 'M');
			}

			$scope.addressSliderCloseBtn = function () {
				$scope.cc.BillingAddressId = "";
				global.slideModalShow('#addressSlider', '.page-header', 'M');
			}

			$scope.$on('openCreditCardSlider', function (evt, args) {
				if (args && args.TotalAmount) {
					$scope.cc.TotalAmount = args.TotalAmount;
				}
				global.slideModalShow('#creditCardInfoSlider', '.page-header', 'S');
				getAddressList(true);
			});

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
				OrganizationId: _orgId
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
				API.get("/Organization/GetOrgBillingAddress/" + _orgId).then(function (data) {
					$scope.addressList = data.Data;
					$scope.addressList.push({ Id: -1, Value: "Add New Address" });
					if ($scope.addressList.length === 1) {
						global.slideModalShow('#addressSlider', '.page-header', 'M');
					}
					if (init) {
						$scope.cc.BillingAddressId = $scope.addressList[0].Id;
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

			getCountryList();
			getAddressTypeList();

			$scope._saveAddress = function () {

				if ($scope._newAddress.PhoneNumber) {
					$scope._newAddress.PhoneNumber = global.removeSpecialCharsFromNumber($scope._newAddress.PhoneNumber);
				}
				API.post("/CoachProfile/SaveUserAddress", JSON.stringify($scope._newAddress)).then(function (data) {
					getAddressList(false);
					$scope.cc.BillingAddressId = data.Data;
					global.slideModalShow('#addressSlider', '.page-header', 'M');
				});
			}

		}]);
})(angular.module('AdminCoachModuleSPA'));