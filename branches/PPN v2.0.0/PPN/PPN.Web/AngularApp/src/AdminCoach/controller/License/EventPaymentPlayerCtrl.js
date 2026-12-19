(function (module) {
	module.controller('EventPaymentPlayerCtrl', ['$scope', 'API', '$compile', '$location', '$timeout', 'CommonLookupService', '$filter', '$interval', 'dialogService', 'OrgRoleService',
		function ($scope, API, $compile, $location, $timeout, CommonLookupService, $filter, $interval, dialogService, OrgRoleService) {

			$scope.cc = {};
			$scope.chkTermsPolicies = false;
			$scope._timer = "10:00";
			var timerSeconds = 600; // 10 mins
			var interval;
			$scope.PPNlogo = baseURL + '/WebContent/Assets/images/logo-sm.png';

			var eventOwnerOrganizationId = 0;

			var _orgId = 0;
			if (localStorage._OrgId && localStorage._OrgId !== '0') {
				_orgId = parseInt(localStorage._OrgId);
			}

			var init = function () {
				$scope.cc = {
					CreditCardNumber: "",
					CardExpirationMonth: "",
					CardExpirationYear: "",
					CardName: "",
					CardCvv2: "",
					TotalAmount: 0,
					OrganizationId: 0,
					BillingAddressId: "",
					EventMetaId: 0
				};
				$scope.eventParams = {};
			}
			init();
			$scope._singleFeeForGroupEvent = false;
			$scope._singleFeeForGroupEventTotalAmt = 0;

			$scope.isCreditCardNumberValid = false;
			$scope._confirmationNumber = "";

			$scope.creditCardPayment = function () {

				if (!$scope.chkTermsPolicies) {
					alert("Please accept terms & policies to proceed.");
					return;
				}
				dialogService.showDialog('Payment Confirmation', 'Do you want to proceed with the payment?')
					.then(function () {
						//yes
						var autoSignUpForEvent = ($scope.eventParams.AutoSignUpForEvent === undefined || $scope.eventParams.AutoSignUpForEvent === null) ? true : $scope.eventParams.AutoSignUpForEvent;
						var saveObj = {
							TotalAmount: ($scope.cc.TotalAmount > 0) ? $scope.cc.TotalAmount : 0,
							Remarks: "Event sign up",
							PaymentMethodSystemName: "CreditCard",
							CardType: "",
							CardName: $scope.cc.CardName,
							BillingAddressId: $scope.cc.BillingAddressId,
							CreditCardNumber: ($scope.isCreditCardNumberValid) ? $scope.cc.CreditCardNumber : "",
							CardCvv2: $scope.cc.CardCvv2,
							CardExpirationMonth: $scope.cc.CardExpirationMonth,
							CardExpirationYear: $scope.cc.CardExpirationYear,
							EventMetaId: $scope.cc.EventMetaId,
							AutoSignUpForEvent: autoSignUpForEvent,
							CouponCode: $scope._couponCode
						};

						var saveUrl = "/Scheduler/EventPaymentUpdate";
						if ($scope.eventParams.MultipleEvents === true) {
							saveObj.EventMetaIds = $scope.cc.EventMetaIds;
							saveUrl = "/Scheduler/MultipleEventPaymentUpdate";
						}
						else {
							saveObj.EventMetaId = $scope.cc.EventMetaId;
						}

						API.post(saveUrl, JSON.stringify(saveObj)).then(function (data) {
							$scope._confirmationNumber = data.Data;
							$scope.paymentSuccessMsgSlider();
							var org = global.getMatchedPropertyByProperty(rolelist, 'OrganizationId', eventOwnerOrganizationId, null);
							if (!org) {
								getCurrentUserRolesAndSetOrgRole(_orgId, { Reload: true });
							}
						});
					}, function () {
						//no
					});
			}

			$scope.cashOrChequePayment = function () {
				dialogService.showDialog('Payment Confirmation', 'Do you want to proceed with check or cash payment?')
					.then(function () {
						//yes
						var autoSignUpForEvent = ($scope.eventParams.AutoSignUpForEvent === undefined || $scope.eventParams.AutoSignUpForEvent === null) ? true : $scope.eventParams.AutoSignUpForEvent;
						var saveObj = {
							EventMetaId: $scope.cc.EventMetaId,
							AutoSignUpForEvent: autoSignUpForEvent,
							CouponCode: $scope._couponCode
						};
						var saveUrl = "/Scheduler/EventPaymentUpdateCashCheque";
						if ($scope.eventParams.MultipleEvents === true) {
							saveObj.EventMetaIds = $scope.cc.EventMetaIds;
							saveUrl = "/Scheduler/MultipleEventPaymentUpdateCashCheque";
						}
						else {
							saveObj.EventMetaId = $scope.cc.EventMetaId;
						}

						API.post(saveUrl, JSON.stringify(saveObj)).then(function (data) {
							global.slideModalShow('#creditCardInfoSlider', '.page-header', 'L');
							setTimeout(function () { location.reload(); }, 500);
							var org = global.getMatchedPropertyByProperty(rolelist, 'OrganizationId', eventOwnerOrganizationId, null);
							if (!org) {
								getCurrentUserRolesAndSetOrgRole(_orgId, { Reload: false });
							}
						});
					}, function () {
						//no
					});
			};

			$scope.onSelectedAddressChange = function () {
				if ($scope.cc.BillingAddressId == -1) {
					global.slideModalShow('#addressSlider', '.page-header', 'M');
				}
			};

			$scope.creditCardInfoSliderCompExp = function () {
				global.slideModalMinMax('#creditCardInfoSlider', '.page-header', 'S');
			};

			$scope.creditCardInfoSliderCloseBtn = function () {
				global.slideModalShow('#creditCardInfoSlider', '.page-header', 'S');
			};

            $scope.$on('openEventPaymentSlider', function (evt, args) {

				init();
				$scope.cc.TotalAmount = "";

				$scope.chkTermsPolicies = false;
				$("#tikCCTermsAndPolicy").prop("checked", false);

				var size = $(window).width() < 768 ? 'F' : 'S';
				global.slideModalShow('#creditCardInfoSlider', '.page-header', size);
				getAddressList(true);

				eventOwnerOrganizationId = args.OwnerOrganizationId;// to check new coach signup for new org

				if (args.MultipleEvents === true) {
					$scope.cc.EventMetaIds = args.EventMetaIds;
				}
				else {
					$scope.cc.EventMetaId = args.EventMetaId;
				}
				$scope._singleFeeForGroupEvent = args.SingleFeeForGroupEvent;  //SingleFeeForGroupEvent flage
				$scope._singleFeeForGroupEventTotalAmt = args.TotalAmount; // if SingleFeeForGroupEvent is true then total amount assign .
				//$scope.totalAmountBeforeDiscount = $scope.cc.TotalAmount;
				$scope._discountAmount = 0;
				$scope._couponCode = "";
				$scope.showAddDiscountCoupon = true;
				$scope.eventTitle = args.EventTitle;
				$scope.eventParams = args;

				// Get event fee
				$scope._applyDiscountCoupon(true);

				if (interval) {
					$interval.cancel(interval);
				}

				timerSeconds = 600;
				$scope._timer = "10:00";

				interval = $interval(function () {
					timerSeconds -= 1;
					$scope._timer = '0' + parseInt(timerSeconds / 60) + ':' + ((timerSeconds % 60) < 10 ? ('0' + (timerSeconds % 60)) : (timerSeconds % 60));
				}, 999, 600);



			});

			$scope.validYearLookupForCC = CommonLookupService.validYearLookupForCreditCard();

			// payment success msg
			$scope.paymentSuccessMsgSlider = function () {
				global.slideModalShow('#evtPaymentMsgSlider', '.page-header', 'S');
			};

			var paymentSuccessMsgClose = function () {
				global.slideModalShow('#creditCardInfoSlider', '.page-header', 'M');
				init();
				setTimeout(function () { location.reload(); }, 1000);
			};

			$scope.evtPaymentMsgSliderCompExp = function () {
				global.slideModalMinMax('#evtPaymentMsgSlider', '.page-header', 'S');
			};

			$scope.evtPaymentMsgSliderCloseBtn = function () {
				global.slideModalShow('#evtPaymentMsgSlider', '.page-header', 'S');
				paymentSuccessMsgClose();
			};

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
				OrganizationId: 0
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
			};

			$scope.onSelectedCountryChange = function (countryId) {
				if (!countryId) {
					return;
				}
				API.get("/Values/GetState/" + countryId).then(function (data) {
					$scope.stateList = data;
					$scope._newAddress.StateProvince = ($scope.stateList.length > 0) ? $scope.stateList[0].Id : '';
				});
			};

			var getAddressList = function (init) {
				API.get("/Profile/GetBillingAddress").then(function (data) {
					$scope.addressList = data.Data;
					$scope.addressList.push({ Id: -1, Value: "Add New Address" });
					if ($scope.addressList.length === 1) {
						global.slideModalShow('#addressSlider', '.page-header', 'M');
					}
					if (init) {
						$scope.cc.BillingAddressId = $scope.addressList[0].Id;
					}
				});
			};

			var getAddressTypeList = function () {
				API.get("/Values/GetAddressType").then(function (data) {
					$scope.addressTypeList = data;
					var tempAddressId = global.getMatchedPropertyByProperty($scope.addressTypeList, 'Value', 'Billing', 'Id');
					$scope._newAddress.AddressTypeId = (tempAddressId) ? tempAddressId : '';
				});
			};

			getCountryList();
			getAddressTypeList();

			$scope._saveAddress = function () {
				if ($scope._newAddress.PhoneNumber) {
					$scope._newAddress.PhoneNumber = global.removeSpecialCharsFromNumber($scope._newAddress.PhoneNumber);
				}
				API.post("/Profile/SaveUserAddress", JSON.stringify($scope._newAddress)).then(function (data) {
					getAddressList(false);
					$scope.cc.BillingAddressId = data.Data;
					global.slideModalShow('#addressSlider', '.page-header', 'M');
				});
			};

			$scope.addressSliderCompExp = function () {
				global.slideModalMinMax('#addressSlider', '.page-header', 'M');
			};

			$scope.addressSliderCloseBtn = function () {
				$scope.cc.BillingAddressId = "";
				global.slideModalShow('#addressSlider', '.page-header', 'M');
			};

			//Discount coupon
			$scope._discountAmount = 0;
			$scope.totalAmountBeforeDiscount = 0;
			$scope._couponCode = "";
			$scope.showAddDiscountCoupon = true;

            //To disable cash check payment for invitee
            $scope._showCashCheckOption = true;

			$scope._applyDiscountCoupon = function (removeCoupon) {

				if (!removeCoupon && !$scope._couponCode) {
					return;
				}

				if (removeCoupon) {
					$scope._couponCode = "";
				}

				var couponCode = $scope._couponCode;
				var eventMetaId = $scope.cc.EventMetaId;
				var eventFeeUrl = "";

				if ($scope.eventParams.MultipleEvents === true) {
					eventMetaId = $scope.cc.EventMetaIds;
					eventFeeUrl = "/Scheduler/GetMultipleEventFee?eventMetaIds=" + eventMetaId.toString() + "&couponCode=" + couponCode;
				}
				else {
					eventFeeUrl = "/Scheduler/GetEventFee/" + eventMetaId + "?couponCode=" + couponCode;
				}

				API.get(eventFeeUrl, { ShowLoader: true }).then(function (data) {
					data = data.Data;
					if (data) {
						$scope.totalAmountBeforeDiscount = $filter('number')($scope.cc.TotalAmount, 2).replace(',', '');
						$scope.cc.TotalAmount = $filter('number')(data.CheckOutPrice, 2);
						// $scope.cc.TotalAmount = ($scope._singleFeeForGroupEvent == true) ? $scope._singleFeeForGroupEventTotalAmt : $filter('number')(data.CheckOutPrice, 2).replace(',', '');
						$scope._discountAmount = $filter('number')(data.DiscountAmount, 2).replace(',', '');
						if (removeCoupon) {
							$scope.showAddDiscountCoupon = true;
							$scope._couponCode = "";
						}
						else {
							$scope.showAddDiscountCoupon = false;
                        }

                        $scope._showCashCheckOption = data.DisableCashCheck;
                        
					}

				}, function (data) {
					$scope._couponCode = "";
				});

			};


			/*
			$scope._applyDiscountCoupon = function (removeCoupon) {
	    
				if (!removeCoupon && !$scope._couponCode) {
					return;
				}
	    
				if (removeCoupon) {
					$scope._couponCode = "";
				}
	    
				var couponCode = $scope._couponCode;
				var eventMetaId = $scope.cc.EventMetaId;
	    
				API.get("/Scheduler/GetEventFee/" + eventMetaId + "?couponCode=" + couponCode, { ShowLoader: true }).then(function (data) {
					data = data.Data;
					if (data) {
						$scope.totalAmountBeforeDiscount = $filter('number')($scope.cc.TotalAmount, 2);
						$scope.cc.TotalAmount = $filter('number')(data.CheckOutPrice, 2);
						$scope._discountAmount = $filter('number')(data.DiscountAmount, 2);
						if (removeCoupon) {
							$scope.showAddDiscountCoupon = true;
							$scope._couponCode = "";
						}
						else {
							$scope.showAddDiscountCoupon = false;
						}
					}
	    
				}, function (data) {
					$scope._couponCode = "";
				});
			}
			*/

			global.sliderResize();

		}]);
})(angular.module('AdminCoachModuleSPA'));