
(function (module) {
	module.controller('AddPlayerInProgramExecuteCtrl', ['$scope', 'API', '$compile', '$location', '$timeout', 'CommonLookupService', '$interval', 'dialogService', '$filter',
		function ($scope, API, $compile, $location, $timeout, CommonLookupService, $interval, dialogService, $filter) {

			var _orgId = 0;
			if (localStorage['_OrgId']) {
				_orgId = localStorage['_OrgId'];
			}

			$scope.addPlayer = {};

			$scope._eventDetail = {};


			//$scope.addPlayer.CurrentSeasonOnly = false;
			//$scope.addPlayer.Type = false;


			var getPlayersDataSource = function () {
				var playersList = {
					dataSource: {
						schema: {
							data: function (data) {
								var dataList = data["PlayersForEventLst"];
								return dataList || [];
							},
							total: function (data) {
								return data["Pagination"].TotalRecords || 0;
							}
						},
						transport: {
							read: function (e) {
								var dir = "";
								var field = "";
								if (e.data.sort != undefined && e.data.sort[0] != undefined) {
									field = e.data.sort[0].field;
									dir = e.data.sort[0].dir;
								}
								var filterOptions = {};
								filterOptions.SearchText = $scope.addPlayer.Name ? $scope.addPlayer.Name : '';
								filterOptions.OrganizationId = _orgId;
								filterOptions.EventMetaId = $scope._eventMetaId;
								filterOptions.Page = e.data.page,
									filterOptions.PageSize = e.data.pageSize,
									filterOptions.Dir = dir,
									filterOptions.Field = field,
									filterOptions.ShowAll = false,
									API.getWithParams('/Scheduler/PlayersForEventGet', filterOptions).then(function (data) {
										e.success(data["Data"]);
									});
							}
						},
						pageSize: 20,
						serverPaging: true,
						serverSorting: true
					},
					rowTemplate: kendo.template($("#playerListTemplate").html()),
					sortable: true,
					pageable: {
						pageSize: 20,
						pageSizes: [20, 50, 100, 200],
						refresh: true,
						messages: {
							itemsPerPage: ""
						}
					},
					columns: [{
						title: "Name",
						field: "NameWithTeam",
						width: "50%"
					},
					//{
					//    title: "Member Type",
					//    field: "InviteeType",
					//    width: "15%"
					//},
					{
						title: "Date Of Birth",
						field: "BirthDate",
						width: "10%"
					}, {
						title: "Graduation Year",
						field: "GraduationYear",
						width: "12%"
					},
					{
						title: "Position",
						field: "PlayerPosition",
						width: "10%"
					},
					{
						title: "Payment Status",
						field: "EventPaymentStatusName",
						width: "13%"
					},
					{
						title: "Status",
						field: "SignupStatus",
						width: "10%"
					},

					{
						title: "",
						field: "",
						width: "10%"
					}
					],
				}
				return playersList;
			};
			$scope._eventFee = 0;
			$scope._eventMetaId = 0;
			$scope._isSingUpRequred = false;

			$scope.cashChequeUpdateModel = {
				PlayerName: '',
				ProfileImage: '',
				ChequeAmount: '',
				ChequeNumber: ''
			};

			var call = false;
			var callBackFunction = null;
			var _HH = false;
			$scope.$on('openPlayersListSlider', function (evt, parms, callBack) {
				$scope._eventFee = 0;
				$scope._eventMetaId = 0;
				callBackFunction = callBack;

				if (parms.EventType == 'HH') {
					_HH = true;
				}

				if (parms.EventFee > 0) {
					$scope._eventFee = parms.EventFee;
				}

				if (parms.EventMetaId > 0) {
					$scope._eventMetaId = parms.EventMetaId;
				}
				$scope.addPlayer.Name = "";
				if (!call) {

					$scope.players_kOptions = getPlayersDataSource();
					call = true;

				} else {

					$scope.searchByPlayerName();

				}
				$scope._isSingUpRequred = parms.IsSingUpRequred;
				global.slideModalShow('#addPlayerInProgramExecuteSlider', '.page-header', 'L');

			});

			$scope.addPlayerInProgramExecuteSliderCloseBt = function () {
				global.slideModalShow('#addPlayerInProgramExecuteSlider', '.page-header', 'L');
				$('#addPlayerInProgramExecuteSlider.popupSlide').removeAttr('size');
			};

			$scope.addPlayerInProgramExecuteSliderCompExp = function () {
				global.slideModalMinMax('#addPlayerInProgramExecuteSlider', '.page-header');
			};


			$scope.addPlayerInHHSliderCloseBt = function () {
				global.slideModalShow('#addPlayerInHHSlider', '.page-header', 'L');
				$('#addPlayerInHHSlider.popupSlide').removeAttr('size');
			};

			$scope.addPlayerInHHSliderCompExp = function () {
				global.slideModalMinMax('#addPlayerInHHSlider', '.page-header');
			};

			$scope.searchByPlayerName = function () {
				var grid = $("#playersTemplateGrid").data("kendoGrid");
				grid.dataSource.page(1);
			}


			var getEventDetail = function (eventMetaID) {
				var detailParams = {
					EventMetaId: eventMetaID,
					OwnerOrganizationId: _orgId,
					UserTimezone: global.userTimezoneOffset,
					OverrideByEventTimeZone: true
				};
				API.getWithParams('/Scheduler/GetEventDetailById', detailParams).then(function (data) {
					$scope._eventDetail = data;
				});
			};


			var _userId = 0;
            $scope.getUserDetails = function (item) {

                getEventDetail($scope._eventMetaId);

                $scope.cashChequeUpdateModel.PlayerName = item.Name;

                if (item.ProfileImage) {
                    $scope.cashChequeUpdateModel.ProfileImage = (item.ProfileImage + '?' + new Date().getTime());
                } else {
                    $scope.cashChequeUpdateModel.ProfileImage = (baseURL + '/Content/assets/images/ppn/user.jpg' + '?' + new Date().getTime());
                }

                if ($scope._eventFee > 0) {
                    var data = {};
                    data.TotalAmount = $scope._eventFee;
                    _userId = item.UserId;

                    if (item.SignupStatus == false && (item.EventPaymentStatusLookUp == 'paid')) {
                        if (confirm("Are you sure you want to sign up for this event?")) {
                            var model = {};
                            if ($scope._isSingUpRequred) {
                                model.AcceptType = "S";
                            } else {
                                model.AcceptType = "A";
                            }
                            model.EventMetaId = $scope._eventMetaId;
                            model.UserId = item.UserId;
                            API.post('/Scheduler/EventSignupUpdate', model).then(function (data) {
                                if (callBackFunction) {
                                    $scope.$emit('eventEmitedName', null);
                                    callBackFunction(true);
                                }
                            });
                        }

                    } else {

                        $scope._paymentSliderOpen(data);
                    }
                } else {
                    if (!$scope._eventMetaId) {
                        return;
                    }
                    if (confirm("Are you sure you want to sign up for this event?")) {
                        var model = {};
                        if ($scope._isSingUpRequred) {
                            model.AcceptType = "S";
                        } else {
                            model.AcceptType = "A";
                        }
                        model.EventMetaId = $scope._eventMetaId;
                        model.UserId = item.UserId;
                        API.post('/Scheduler/EventSignupUpdate', model).then(function (data) {
                            if (callBackFunction) {

                                $scope.addPlayerInProgramExecuteSliderCloseBt();
                                callBackFunction(true);
                            }
                        });
                    }
                }

            };

			//payment process
			$scope._timer = "10:00";
			var timerSeconds = 600; // 10 mins
			var interval;

			$scope.chkTermsPolicies = false;
			$scope.cc = {};
            var init = function () {
                $scope.cc = {
                    CreditCardNumber: "",
                    CardExpirationMonth: "",
                    CardExpirationYear: "",
                    CardName: "",
                    CardCvv2: "",
                    TotalAmount: 0,
                    OrganizationId: _orgId,
                    BillingAddressId: "",
                    OrgLicenseBillIds: ''
                };
            };

            $timeout(function () {
                init();
            }, 1000);

			$scope.cc.isCreditCardNumberValid = false;

			//$scope.creditCardPayment = function () {
			//    if (confirm("Do you want to proceed with the payment?")) {
			//        var saveObj = {
			//            OrganizationId: _orgId,
			//            TotalAmount: ($scope.cc.TotalAmount > 0) ? $scope.cc.TotalAmount : 0,
			//            Remarks: "",
			//            PaymentMethodSystemName: "",
			//            CardType: "",
			//            CardName: $scope.cc.CardName,
			//            BillingAddressId: $scope.cc.BillingAddressId,
			//            CreditCardNumber: ($scope.isCreditCardNumberValid) ? $scope.cc.CreditCardNumber : "",
			//            CardCvv2: $scope.cc.CardCvv2,
			//            CardExpirationMonth: $scope.cc.CardExpirationMonth,
			//            CardExpirationYear: $scope.cc.CardExpirationYear
			//        };
			//        API.post("/License/BillPaymentUpdate", JSON.stringify(saveObj)).then(function (data) {
			//            alert("Thank you for your payment.");
			//            global.slideModalShow('#creditCardInfoSlider', '.page-header', 'S');
			//            init();
			//            setTimeout(function () { location.reload(); }, 500);
			//        });
			//    }
			//}

            $scope.onSelectedAddressChange = function () {
                if ($scope.cc.BillingAddressId == -1) {
                    global.slideModalShow('#addressSlider', '.page-header', 'M');
                }
            };

            $scope.creditCardInfoPESliderCompExp = function () {
                global.slideModalMinMax('#creditCardInfoPESlider', '.page-header', 'S');
            };

            $scope.creditCardInfoPESliderCloseBtn = function () {
                global.slideModalShow('#creditCardInfoPESlider', '.page-header', 'S');
            };

            $scope.addressSliderCompExp = function () {
                global.slideModalMinMax('#addressSlider', '.page-header', 'M');
            };

            $scope.addressSliderCloseBtn = function () {
                $scope.cc.BillingAddressId = "";
                global.slideModalShow('#addressSlider', '.page-header', 'M');
            };

			$scope.validYearLookupForCC = CommonLookupService.validYearLookupForCreditCard();

			$scope._totalDueAmountPayment = function (totalDueAmt) {
				var item = {};
				item.TotalAmount = totalDueAmt;
				item.BillId = $scope._orgLicenseBillIds;
				$scope._paymentSliderOpen(item);
			};

			$scope._paymentSliderOpen = function (item) {
				init();
				initDiscount();

				$scope.cc.TotalAmount = item.TotalAmount;
				getAddressList(true);
				$scope._applyDiscountCoupon(true);

				global.slideModalShow('#creditCardInfoPESlider', '.page-header', 'S');

				if (interval) {
					$interval.cancel(interval);
				}

				timerSeconds = 600;
				$scope._timer = "10:00";

				interval = $interval(function () {
					timerSeconds -= 1;
					$scope._timer = '0' + parseInt(timerSeconds / 60) + ':' + ((timerSeconds % 60) < 10 ? ('0' + (timerSeconds % 60)) : (timerSeconds % 60));
				}, 999, 600);

			};

			$scope.getchkTermsPolicies = function (val) {
				$scope.chkTermsPolicies = val;
			};


			//Discount coupon

			//$scope._discountAmount = 0;
			//$scope.totalAmountBeforeDiscount = 0;
			//$scope.dCode.CouponCode = "";
			//$scope.showAddDiscountCoupon = true;

			$scope.dCode = {
				DiscountAmount: 0,
				TotalAmountBeforeDiscount: 0,
				CouponCode: '',
				ShowAddDiscountCoupon: true
			};

			var initDiscount = function () {
				$scope.dCode = {
					DiscountAmount: 0,
					TotalAmountBeforeDiscount: 0,
					CouponCode: '',
					ShowAddDiscountCoupon: true
				};
			}; initDiscount();


			//Payment
			$scope.creditCardPayment = function () {
				if (!$scope.chkTermsPolicies) {
					alert("Please accept terms & policies to proceed.");
					return;
				}
				dialogService.showDialog('Payment Confirmation', 'Do you want to proceed with the payment?')
					.then(function () {
						var saveUrl = "/Scheduler/EventPaymentUpdate";
						if ($scope._eventDetail.SingleFeeForGroupEvent === true || $scope._eventDetail.IsSeriesIndividual === true) {
							var saveObj = {
								TotalAmount: ($scope.cc.TotalAmount > 0) ? $scope.cc.TotalAmount : 0,
								Remarks: "Event sign up",
								PaymentMethodSystemName: "CreditCard",
								CardType: "",
								CardName: $scope.cc.CardName,
								BillingAddressId: $scope.cc.BillingAddressId,
								CreditCardNumber: ($scope.cc.isCreditCardNumberValid) ? $scope.cc.CreditCardNumber : "",
								CardCvv2: $scope.cc.CardCvv2,
								CardExpirationMonth: $scope.cc.CardExpirationMonth,
								CardExpirationYear: $scope.cc.CardExpirationYear,
								AutoSignUpForEvent: true,
								CouponCode: $scope.dCode.CouponCode
							};
							var tempArray = [];
							tempArray.push($scope._eventMetaId);
							saveObj.EventMetaIds = tempArray;
							saveUrl = "/Scheduler/MultipleEventPaymentUpdate";
						}
						else {
							var saveObj = {
								TotalAmount: ($scope.cc.TotalAmount > 0) ? $scope.cc.TotalAmount : 0,
								Remarks: "Event sign up",
								PaymentMethodSystemName: "CreditCard",
								CardType: "",
								CardName: $scope.cc.CardName,
								BillingAddressId: $scope.cc.BillingAddressId,
								CreditCardNumber: ($scope.cc.isCreditCardNumberValid) ? $scope.cc.CreditCardNumber : "",
								CardCvv2: $scope.cc.CardCvv2,
								CardExpirationMonth: $scope.cc.CardExpirationMonth,
								CardExpirationYear: $scope.cc.CardExpirationYear,
								AutoSignUpForEvent: true,
								CouponCode: $scope.dCode.CouponCode,
								EventMetaId: $scope._eventMetaId
							};
						}
						saveObj.UserId = _userId;
						API.post(saveUrl, JSON.stringify(saveObj)).then(function (data) {
							$scope._confirmationNumber = data.Data;
							$scope.paymentSuccessMsgSlider();
							$scope.$emit('eventEmitedName', null);
							if (callBackFunction) {
								callBackFunction(true);
							}
						});

					}, function (res) {

					});
			}
			// payment success msg
			$scope.paymentSuccessMsgSlider = function () {
				$scope.creditCardInfoPESliderCloseBtn();
				global.slideModalShow('#evtPaymentMsgSlider', '.page-header', 'S');
			}


			$scope.cashOrChequePayment = function () {
				$scope.cashChequeUpdateModel.ChequeAmount = ($scope.dCode.ShowAddDiscountCoupon == true) ? $scope._eventFee : ($scope._eventFee - $scope.dCode.DiscountAmount);
				$scope.cashChequeUpdateModel.ChequeNumber = "";
				global.slideModalShow('#CashChequeUpdateSlider', '.page-header', 'S');
			}


			$scope.saveCashChequeUpdate = function () {
				if ($scope.cashChequeUpdateModel.ChequeAmount > $scope._eventFee) {
					return;
				}
				dialogService.showDialog('Payment Confirmation', 'Do you want to proceed with check or cash payment?')
					.then(function () {
						var saveUrl = "/Scheduler/EventPaymentUpdateCashCheque";
						if ($scope._eventDetail.SingleFeeForGroupEvent === true || $scope._eventDetail.IsSeriesIndividual === true) {
							var saveObj = {
								AutoSignUpForEvent: true,
								EventPaymentId: 0,
								CouponCode: $scope.dCode.CouponCode,
								EventMetaIds: [],
								UserId: _userId,
								OrgId: _orgId,
								EventMetaId: $scope._eventMetaId,
								ChequeNumber: $scope.cashChequeUpdateModel.ChequeNumber,
								ChequeAmount: $scope.cashChequeUpdateModel.ChequeAmount,
							};
							var tempList = [];
							tempList.push($scope._eventMetaId);
							saveObj.EventMetaIds = tempList;
							saveUrl = "/Scheduler/MultipleEventPaymentUpdateCashCheque";
						} else {
							var saveObj = {
								AutoSignUpForEvent: true,
								EventPaymentId: 0,
								CouponCode: $scope.dCode.CouponCode,
								UserId: _userId,
								OrgId: _orgId,
								EventMetaId: $scope._eventMetaId,
								ChequeNumber: $scope.cashChequeUpdateModel.ChequeNumber,
								ChequeAmount: $scope.cashChequeUpdateModel.ChequeAmount,
							};
						}
						API.post(saveUrl, JSON.stringify(saveObj)).then(function (data) {
							global.slideModalShow('#CashChequeUpdateSlider', '.page-header', 'S');
							global.slideModalShow('#creditCardInfoPESlider', '.page-header', 'L');
							$scope.$emit('eventEmitedName', null);
							//setTimeout(function () { location.reload(); }, 500);
							if (callBackFunction) {
								callBackFunction(true);
							}
						});

					});
			};

			$scope.cancelEventCashPayment = function () {
				global.slideModalShow('#CashChequeUpdateSlider', '.page-header', 'S');
				$scope.$emit('eventEmitedName', null);
			}

			$scope._applyDiscountCoupon = function (removeCoupon) {

				if (!removeCoupon && !$scope.dCode.CouponCode) {
					return;
				}
				if (removeCoupon) {
					$scope.dCode.CouponCode = "";
				}
				var couponCode = $scope.dCode.CouponCode;
				var eventMetaId = $scope._eventMetaId;
				var eventFeeUrl = "";

				eventFeeUrl = "/Scheduler/GetEventFee/" + eventMetaId + "?couponCode=" + couponCode;

				API.get(eventFeeUrl, { ShowLoader: true }).then(function (data) {
					data = data.Data;
					if (data) {
						$scope.dCode.TotalAmountBeforeDiscount = $filter('number')($scope.cc.TotalAmount, 2).replace(',', '');
						$scope.cc.TotalAmount = $filter('number')(data.CheckOutPrice, 2).replace(',', '');
						$scope.dCode.DiscountAmount = $filter('number')(data.DiscountAmount, 2).replace(',', '');
						if (removeCoupon) {
							$scope.dCode.ShowAddDiscountCoupon = true;
							$scope.dCode.CouponCode = "";
						}
						else {
							$scope.dCode.ShowAddDiscountCoupon = false;
						}

					}

				}, function (data) {
					$scope.dCode.CouponCode = "";
				});
			}
			//end payment slider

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
				OrganizationId: _orgId,
				UserId: ''
			};



			var initAddress = function () {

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

				var model = {
					OrgId: _orgId,
					UserId: _userId,
					BillingOnly: true,
				};
				API.getWithParams("/Profile/GetUserAddressDdl", model).then(function (data) {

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

			$scope.evtPaymentMsgSliderCloseBtn = function () {
				global.slideModalShow('#evtPaymentMsgSlider', '.page-header', 'S');
				//paymentSuccessMsgClose();
			}

			$scope.CashChequeUpdateSliderCloseBtn = function () {
				global.slideModalShow('#CashChequeUpdateSlider', '.page-header', 'S');
				$scope.$emit('eventEmitedName', null);

			}
			$scope.$on('eventEmitedName', function (event, data) {
				$scope.searchByPlayerName();
			});

			$scope.CashChequeUpdateSliderCompExp = function () {
				global.slideModalShow('#CashChequeUpdateSlider', '.page-header', 'L');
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
				$scope._newAddress.UserId = _userId;

				API.post("/Profile/SaveUserAddress", JSON.stringify($scope._newAddress)).then(function (data) {
					getAddressList(false);
					$scope.cc.BillingAddressId = data.Data;
					global.slideModalShow('#addressSlider', '.page-header', 'M');


					$scope._newAddress.AddressId = 0;
					$scope._newAddress.StreetNumber = "";
					$scope._newAddress.StreetAddress = "";
					$scope._newAddress.City = "";
					$scope._newAddress.ApartmentSuite = "";
					$scope._newAddress.FirstName = "";
					$scope._newAddress.LastName = "";
					$scope._newAddress.Email = "";

				});
			}

			// end Address section

		}]);

})(angular.module('ProgramExecuteModule'));