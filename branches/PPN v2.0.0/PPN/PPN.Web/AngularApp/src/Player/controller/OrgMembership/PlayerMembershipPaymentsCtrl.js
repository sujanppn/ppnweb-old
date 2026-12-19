(function (module) {

    module.controller('PlayerMembershipPaymentsCtrl', ['$http', '$scope', 'API', '$location', '$timeout', '$compile', '$window', '$filter', 'dialogService', 'alertService', 'CommonLookupService', '$rootScope', 'localStorageService',
        function ($http, $scope, API, $location, $timeout, $compile, $window, $filter, dialogService, alertService, CommonLookupService, $rootScope, localStorageService) {

            window.document.title = "Invoices & Payments";
            $('.ppn-float-notification').hide();

            var _orgId = 0;
            if (localStorage._OrgId) {
                _orgId = localStorage._OrgId;
            }

            // if parent
            if (localStorage._UserType) {
                $scope._userType = localStorage._UserType;
            }
            var _selectedChildUserId = 0;
            var _selectedSportsId = 0;
            var _isParent = false;
            if ($scope._userType === "Parent") {
                _isParent = true;
                _selectedChildUserId = localStorageService.getSelectdChildUserId();
                _selectedSportsId = localStorage['_SelectedSportsId'];
            }
            // end if parent

            $scope._orgMembershipBillIds = '';
            $scope._feeWithCrTrAndTotalAmt = 0;

            var initPartialPaymenModel = function () {
                $scope._partialPaymentModel = {
                    RemainAmount: 0.00,
                    BillAmount: 0.00,
                    IsEnablePartialPayment: false,
                    IsEnablePartialPaymentCashCheck: false,
                    EnteredAmount: 0.00,
                    EnteredAmountForCashCheck: 0.00,
                    PayableAmountWithTrCr: 0.00,
                    TrFee: 0.00,
                    CrFee: 0.00,
                    BillDueAmount: 0.00,
                    BillDueAmountForCashCheck: 0.00,
                    MembershipPaidDetailList: []
                };

              
            };
            initPartialPaymenModel();

            $scope.isPending = true;
            $scope.isPaid = true;
            $scope.defaultUserImage = profileImg = baseURL + "/Content/assets/images/ppn/user.jpg";
            $scope._paidPaymentList = [];
            setTimeout(function () {
                $scope.rptMemberShipPaymentPaidGridOptions = {
                    //  toolbar: ["excel"],
                    //excel: {
                    //    fileName: "Status Report.xlsx",
                    //    allPages: true
                    //},
                    dataSource: {
                        schema: {
                            data: function (data) {
                                return data["OrgMembershipBill"] || [];
                            },
                            total: function (data) {
                                return data["Pagination"].TotalRecords || 0;
                            }
                        },
                        transport: {
                            read: function (e) {
                                var dir = "asc";
                                var field = "";
                                if (e.data.sort !== undefined && e.data.sort[0] !== undefined) {
                                    field = e.data.sort[0].field;
                                    dir = e.data.sort[0].dir;
                                }
                                $scope.filterOptions = {
                                    //  OrganizationId: _orgId,
                                    PageNumber: e.data.page,
                                    PageSize: e.data.pageSize,
                                    GetFor: 'paymenthistory', //to get paid bill
                                    ShowAll: 0,
                                    UserId: 0
                                };
                                $scope._paidPaymentList = [];
                                if (_isParent)
                                    $scope.filterOptions.UserId = _selectedChildUserId;
                                API.getWithParams('/OrgMembership/OrgMembershipBillPlayerV2', $scope.filterOptions, true).then(function (data) {

                                    if (data !== undefined && data !== null) {
                                        $scope._paidPaymentList = data.Data.OrgMembershipBill;
                                        e.success(data["Data"]);
                                    }
                                    else {
                                        e.success({ "Pagination": { TotalRecords: 0 }, "OrgMembershipBill": [] });
                                    }
                                }, function (err) {
                                    console.log(err);
                                    e.success({ "Pagination": { TotalRecords: 0 }, "OrgMembershipBill": [] });
                                });
                            }
                        },
                        pageSize: 25,
                        serverPaging: true,
                        serverSorting: true
                    },
                    //excelExport: function (e) {
                    //    var sheet = e.workbook.sheets[0];
                    //    for (var i = 0; i < sheet.rows.length; i++) {
                    //        // sheet.rows[i].cells.reverse();
                    //        for (var ci = 0; ci < sheet.rows[i].cells.length; ci++) {
                    //            sheet.rows[i].cells[ci].hAlign = "right";
                    //        }
                    //    }
                    //},
                    rowTemplate: kendo.template($("#rptIrptMemberShipPaymentPaidTemplate").html()),
                    sortable: true,
                    pageable: {
                        pageSize: 25,
                        pageSizes: [25, 50, 75, 100],
                        refresh: true,
                        messages: {
                            itemsPerPage: ""
                        }
                    },
                    columns: [
                        {
                            title: "Organization",
                            field: "OrganizationName",
                            width: 80
                        },
                        {
                            title: "Fee Category",
                            field: "MembershipFeeCategory",
                            width: 80
                        },
                        {
                            title: "Membership",
                            field: "",
                            width: 110
                        },
                        {
                            title: "Membership Fee",
                            field: "MembershipFee",
                            width: 50
                        },
                        {
                            title: "Discount",
                            field: "DiscountAmt",
                            width: 30
                        },
                        {
                            title: "Paid",
                            field: "PaidBillAmount",
                            width: 30
                        },
                        {
                            title: "<span><b> Due Amount</b><span>",
                            field: "BillDueAmount",
                            width: 40
                        },
                        {
                            title: "<span><b>Unverified Amount</b><span>",
                            field: "UnverifiedAmount",
                            width: 60
                        },
                        {
                            title: "Paid Date",
                            field: "PaidDate",
                            width: 40
                        },
                        {
                            title: " Details",
                            field: "",
                            width: 30
                        }
                    ]
                };
            });
            $scope.reloadMembershipPaymentRpt = function () {
                var grid = $("#rptMemberShipPaymentGrid").data("kendoGrid");
                grid.dataSource.page(1);
            };
            $scope.getPlayerPublicProfile = function (userId) {
                $scope.$broadcast('playerPublicProfile', { UserId: userId });
            };
            $scope._pendingPaymetList = [];
            $scope._totalPadingAmount = 0;
            var getOrgMembershipBillPlayer = function () {
                $scope._totalPadingAmount = 0;
                var requestModel = {};
                requestModel.GetFor = 'pending';
                requestModel.ShowAll = 1;
                if (_isParent)
                    requestModel.UserId = _selectedChildUserId;
                API.getWithParams("/OrgMembership/OrgMembershipBillPlayerV2", requestModel, { ShowLoader: true }).then(function (data) {
                    $scope._pendingPaymetList = [];
                    $scope._orgMembershipBillIds = '';
                    if (data && data.Data) {
                        angular.copy(data.Data.OrgMembershipBill, $scope._pendingPaymetList);
                        if ($scope._pendingPaymetList.length > 1) {
                            for (var i = 0; i < $scope._pendingPaymetList.length; i++) {
                                $scope._totalPadingAmount += $scope._pendingPaymetList[i].BillTotalAmt;
                            }
                        } else {
                            if ($scope._pendingPaymetList.length) {
                                $scope._totalPadingAmount += $scope._pendingPaymetList[0].BillTotalAmt;
                                $scope.isPaySingle = true;
                            }
                        }
                        groupOrg($scope._pendingPaymetList);
                    }
                });
            }; getOrgMembershipBillPlayer();

            //payment process
            $scope._ccInfo = {};
            $scope._showCreditCardInfo = false;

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
                    OrgLicenseBillIds: '',
                    SaveCreditCard: true
                };
            };
            $scope.policies = {};
            $scope._membershipPaymentSuccess = {};
            $timeout(function () {
                init();
            }, 1000);
            $scope.isCreditCardNumberValid = false;
            $scope.onSelectedAddressChange = function () {
                initAddressForm();
                getCountryList();
                getAddressTypeList();
                if ($scope.cc.BillingAddressId == -1) {
                    global.slideModalShow('#addressSlider', '.page-header', 'M');
                }
            };
            $scope.creditCardPendingPaymentSliderCompExp = function () {
                global.slideModalMinMax('#creditCardPendingPaymentSlider', '.page-header', 'S');
            };
            $scope.creditCardPendingPaymentSliderCloseBtn = function () {
                global.slideModalShow('#creditCardPendingPaymentSlider', '.page-headercreditCardPendingPaymentSlider', 'S');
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
                $scope.cc.TotalAmount = totalDueAmt;
                global.slideModalShow('#creditCardPendingPaymentSlider', '.page-header', 'S');
            };

            var orgTrFeeSetting;
            var getTransactionFeeSetting = function (_orgId, billDueAmount) {
                API.get("/organization/GetPPNTransactionFee/" + _orgId).then(function (res) {
                    if (res.Data && res.Data.length) {
                        orgTrFeeSetting = res.Data;
                        orgTrFeeSetting.sort(function (a, b) { return a.UptoCost - b.UptoCost; });

                        var totalAmoutWithCcTr = calculateMembershipFeeFromDueAmount(parseFloat(billDueAmount));

                        $scope._feeWithCrTrAndTotalAmt = totalAmoutWithCcTr;
                    }
                });
            };
            // getTransactionFeeSetting();

            $scope._orgMembershipBillId = 0;

            $scope._paymentSliderOpen = function (item) {
                initPartialPaymenModel();
                $scope.policies.ChkTermsPolicies = false;
                getTransactionFeeSetting(item.OrganizationId, item.BillDueAmount);
                //var tr = 0.00;
                //var cr = 0.00;
                //var totalAmt = 0.00;
                //tr = Math.round(parseFloat(item.TransactionFee) * 100) / 100;
                //cr = Math.round(parseFloat(item.CreditCardFee) * 100) / 100;
                //totalAmt = Math.round(parseFloat(item.BillTotalAmt) * 100) / 100;
                $scope._partialPaymentModel.BillAmount = item.BillTotalAmt;
                $scope._partialPaymentModel.BillDueAmount = parseFloat(item.BillDueAmount);
                $scope._partialPaymentModel.EnteredAmount = parseFloat(item.BillDueAmount);
                $scope.cc.TotalAmount = item.BillTotalAmt;
                $scope._orgMembershipBillId = item.OrgMembershipBillId;
                getUserCreditCardInfo();
                getAddressList(true);
                setTimeout(function () {
                    global.slideModalShow('#creditCardPendingPaymentSlider', '.page-header', 'S');
                }, 200);
            };

            var calculateMembershipFeeFromDueAmount = function (amount) {

                var tempTrFee = 0.00;
                var tempCrFee = 0.00;

                var mainFee = 0.00;
                mainFee = parseFloat(amount);
                if (orgTrFeeSetting.length) {
                    var a = orgTrFeeSetting.filter(function (p) { return mainFee > p.UptoCost; });
                    var len = a.length;
                    if (orgTrFeeSetting.length === a.length) len = len - 1;
                    tempTrFee = parseFloat(orgTrFeeSetting[len].TransactionFee);
                }
                else {
                    tempTrFee = 0.00;
                }
                var tempTransactionFee = tempTrFee;
                tempCrFee = parseFloat((mainFee + tempTransactionFee) * 3.5 / 100) + 0.30;

                var tr = 0.00;
                var cr = 0.00;
                var totalAmt = 0.00;
                tr = Math.round(parseFloat(tempTrFee) * 100) / 100;
                cr = Math.round(parseFloat(tempCrFee) * 100) / 100;
                totalAmt = Math.round(parseFloat(amount) * 100) / 100;

                var totalPayableAmoutWithCcTr = (tr + cr + totalAmt);
                return totalPayableAmoutWithCcTr;
            };

            $scope.calculateMembershipFee = function (val) {

                if ($scope._partialPaymentModel.EnteredAmount > 0) {

                    if ($scope._partialPaymentModel.EnteredAmount > $scope._partialPaymentModel.BillDueAmount) {
                        $scope._partialPaymentModel.EnteredAmount = $scope._partialPaymentModel.BillDueAmount;
                    }
                    var mainFee = 0.00;
                    mainFee = parseFloat($scope._partialPaymentModel.EnteredAmount);
                    if (orgTrFeeSetting.length) {
                        var a = orgTrFeeSetting.filter(function (p) { return mainFee > p.UptoCost; });
                        var len = a.length;
                        if (orgTrFeeSetting.length === a.length) len = len - 1;
                        $scope._partialPaymentModel.TrFee = parseFloat(orgTrFeeSetting[len].TransactionFee);
                    }
                    else {
                        $scope._partialPaymentModel.TrFee = 0.00;
                    }
                    var tempTransactionFee = $scope._partialPaymentModel.TrFee;
                    $scope._partialPaymentModel.CrFee = parseFloat((mainFee + tempTransactionFee) * 3.5 / 100) + 0.30;

                    var tr = 0.00;
                    var cr = 0.00;
                    var totalAmt = 0.00;
                    tr = Math.round(parseFloat($scope._partialPaymentModel.TrFee) * 100) / 100;
                    cr = Math.round(parseFloat($scope._partialPaymentModel.CrFee) * 100) / 100;
                    totalAmt = Math.round(parseFloat($scope._partialPaymentModel.EnteredAmount) * 100) / 100;

                    var totalPayableAmoutWithCcTr = (tr + cr + totalAmt);

                    $scope._partialPaymentModel.PayableAmountWithTrCr = totalPayableAmoutWithCcTr;
                    $scope._partialPaymentModel.RemainAmount = ($scope._partialPaymentModel.BillDueAmount - $scope._partialPaymentModel.EnteredAmount);

                    if ($scope._partialPaymentModel.EnteredAmount > $scope._partialPaymentModel.BillDueAmount) {
                        $scope._partialPaymentModel.RemainAmount = 0.00;
                    }
                } else {
                    $scope._partialPaymentModel.PayableAmountWithTrCr = 0.00;
                }
            };

            $scope.checkCashCheckFee = function () {

                if (parseFloat($scope._partialPaymentModel.EnteredAmountForCashCheck) > parseFloat($scope._partialPaymentModel.BillDueAmountForCashCheck)) {
                    alert("Entered amount cannot be greater than due amount.");
                    $timeout(function () {
                        $scope._partialPaymentModel.EnteredAmountForCashCheck = $scope._partialPaymentModel.BillDueAmountForCashCheck;
                    }, 200);
                }
            };

            $scope.getIsEnablePartialPayment = function (value) {
                if (value) {
                    $scope.calculateMembershipFee($scope._partialPaymentModel.EnteredAmount);
                }
            };

            $scope.creditCardPaymentSliderCloseBtn = function () {
                global.slideModalShow('#creditCardPendingPaymentSlider', '.page-header', 'S');
            };

            $scope._payTotalDueAmt = function (amt) {
                $scope.cc.TotalAmount = amt;
                var billIds = '';
                var billIdsList = [];
                angular.forEach($scope._listOfDueMembershipFee, function (item, key) {
                    billIdsList.push(item.OrgMembershipBillId);
                });
                billIds = billIdsList.toString();
                getAddressList(true);
                $('#errorMessage').hide();
                global.slideModalShow('#creditCardPendingPaymentSlider', '.page-header', 'S');
            };

            $scope.getchkTermsPolicies = function (val) {
                $scope.chkTermsPolicies = val;
            };
            $scope.creditCardPayment = function () {



                if ($scope._partialPaymentModel.IsEnablePartialPayment === false) {
                    $scope._partialPaymentModel.PayableAmountWithTrCr = calculateMembershipFeeFromDueAmount($scope._partialPaymentModel.BillDueAmount);
                }
                if ($scope._partialPaymentModel.EnteredAmount == 0 || $scope._partialPaymentModel.PayableAmountWithTrCr == 0) {
                    return;
                }
                if (!$scope.policies.ChkTermsPolicies) {
                    alertService.showDialog("Terms & Conditions", "Please accept terms & conditions to proceed.")
                        .then(function () {
                        });
                    return;
                }

                dialogService.showDialog("Payment Confirmation", "Do you want to proceed with the payment?").then(function (res) {
                    //if yes
                    var saveObj = {
                        OrgMembershipBillId: $scope._orgMembershipBillId,
                        //TotalAmount: $scope._feeWithCrTrAndTotalAmt,
                        BaseAmount: $scope._partialPaymentModel.EnteredAmount,
                        PaidAmount: $scope._partialPaymentModel.PayableAmountWithTrCr,
                        Remarks: "",
                        PaymentMethodSystemName: "",
                        CardType: "",
                        CardName: $scope.cc.CardName,
                        BillingAddressId: $scope.cc.BillingAddressId,
                        CreditCardNumber: $scope.cc.CreditCardNumber,
                        CardCvv2: $scope.cc.CardCvv2,
                        CardExpirationMonth: $scope.cc.CardExpirationMonth,
                        CardExpirationYear: $scope.cc.CardExpirationYear,
                        CardId: ($scope._showCreditCardInfo) ? $scope._ccInfo.Id : '',
                        SaveCreditCard: true,
                        UserId: 0
                    };
                    //  console.log(JSON.stringify(saveObj));
                    // return;
                    if (_isParent)
                        saveObj.UserId = _selectedChildUserId;

                    API.post("/OrgMembership/OrgMembershipCreditCardPartialPaymentPlayer", JSON.stringify(saveObj)).then(function (data) {
                        global.slideModalShow('#creditCardPendingPaymentSlider', '.page-header', 'S');
                        init();
                        getOrgMembershipBillPlayer();
                        $scope.reloadMembershipPaymentRpt();
                        setTimeout(function () { $rootScope.reCallDuePaymentNotification(); }, 1000);
                        $('.ppn-float-notification').hide();

                        if (data && data.Data) {
                            $scope._membershipPaymentSuccess = data.Data;
                            global.slideModalShow('#membershipPaymentSuccessSlider', '.page-header', 'S');
                        }

                    });
                });
            };
            var vali = 0;

            $scope.$watch('_partialPaymentModel.EnteredAmount', function () {

                if (parseFloat($scope._partialPaymentModel.EnteredAmount) > parseFloat($scope._partialPaymentModel.BillDueAmount)) {
                    $scope._partialPaymentModel.EnteredAmount = $scope._partialPaymentModel.BillDueAmount;
                    $('#errorMessage').show();
                } else {
                    //vali = 0;
                }
                if ($scope._partialPaymentModel.EnteredAmount > 0 && orgTrFeeSetting && orgTrFeeSetting.length > 0) {
                    $scope.calculateMembershipFee($scope._partialPaymentModel.EnteredAmount);
                } else {
                    $scope._partialPaymentModel.PayableAmountWithTrCr = 0.00;
                }
                setTimeout(function () {
                    $("#errorMessage").fadeOut(3000);
                }, 3000);

            }, true);

            $scope.membershipPaymentSuccessSliderCloseBtn = function () {
                global.slideModalShow('#membershipPaymentSuccessSlider', '.page-header', 'S');
            };

            var getUserCreditCardInfo = function () {
                var url = "/License/CardNumberGet";
                if (_isParent)
                    url = "/License/CardNumberGet?userId=" + _selectedChildUserId;
                API.get(url).then(function (data) {
                    if (data.Data) {
                        if (data.Data.CardExpirationMonth) {
                            data.Data.CardExpirationMonthName = data.Data.CardExpirationMonth; //global.getMatchedPropertyByProperty(mapMonths, "Id", data.Data.CardExpirationMonth, "Value");
                        }
                        if (data.Data.CardExpirationYear) {
                            data.Data.CardExpirationFullYear = data.Data.CardExpirationYear; //(new Date()).getFullYear().toString().substring(0, 2) + data.Data.CardExpirationYear;
                        }
                        $scope._ccInfo = data.Data;
                        $scope._showCreditCardInfo = true;
                    }
                    else {
                        $scope._ccInfo = null;
                        $scope._showCreditCardInfo = false;
                    }
                });
            }; //getUserCreditCardInfo();

            $scope.showHideCreditCardBtn = function () {
                $scope._showCreditCardInfo = !$scope._showCreditCardInfo;
            };


            $scope.cashCheckPlayerMembershipPayment = function () {
                dialogService.showDialog('Payment Confirmation', 'Do you want to proceed with check or cash payment?')
                    .then(function () {
                        //yes
                        $scope.cc.CardName = "";
                        var sendToObj = {};
                        sendToObj.OrgMembershipBillId = $scope._orgMembershipBillId;
                        sendToObj.PaidAmount = $scope._partialPaymentModel.EnteredAmount;
                        sendToObj.BaseAmount = $scope._partialPaymentModel.EnteredAmount;
                        API.post("/OrgMembership/OrgMembershipCashCheckPaymentPlayerV2", JSON.stringify(sendToObj)).then(function (data) {
                        });
                        $scope.creditCardPendingPaymentSliderCloseBtn();
                        setTimeout(function () { location.reload(); }, 500);
                    }, function () {
                        //no
                    });
            };
            var _currentBillData = {};
            $scope.getDetailsOfMembershipPaid = function (dataItem, isOpenSlider) {
                _currentBillData = dataItem;
                API.get('/OrgMembership/OrgMembershipPaidDetails/' + dataItem.OrgMembershipBillId).then(function (result) {
                    $scope._partialPaymentModel.MembershipPaidDetailList = result.Data;
                    if (!isOpenSlider) {
                        global.slideModalShow('#MembershipPaidDetailsSlider', '.page-header', 'M');
                    }
                   
                });
            };

			$scope.cancelUnverifiedPayments = function (item) {
				dialogService.showDialog('Cancel Confirmation', 'Are you sure you want to cancel ? ')
					.then(function () {
						API.get('/OrgMembership/OrgMembershipUnverifiedPaymentsCancel/' + item.OrgMembershipPaymentId).then(function (data) {
							//console.log(JSON.stringify(data));
							$scope.getDetailsOfMembershipPaid(_currentBillData, true);
						});
					});
			};

            $scope.MembershipPaidDetailsSliderCompExp = function () {
                global.slideModalMinMax('#MembershipPaidDetailsSlider', '.page-header', 'S');
            };
            $scope.MembershipPaidDetailsSliderCloseBtn = function () {
                $scope.reloadMembershipPaymentRpt();
                getOrgMembershipBillPlayer();
                global.slideModalShow('#MembershipPaidDetailsSlider', '.page-header', 'S');
            };

            //end payment slider
            //Address section
            var initAddressForm = function () {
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
            };
            $scope.TotalPadingAmount = 0;
            $scope.isPaySingle = false;
            $scope.pendingPaymetList = [];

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
                $scope.addressList = [];
                var url = "/Profile/GetBillingAddress";
                if (_isParent)
                    url = "/Profile/GetBillingAddress?userId=" + _selectedChildUserId;
                API.get(url).then(function (data) {
                    $scope.addressList = data.Data;
                    $scope.addressList.push({ Id: -1, Value: "Add New Address" });

                    if (init && $scope.addressList.length !== 1) {
                        $scope.cc.BillingAddressId = $scope.addressList[0].Id;
                    }
                });
            };
            $scope.onChangeRecurringPayment = function () {
                //if(cc.RecurringPayment==1)
                //{
                //    $scope.cc.RecurringPaymentEnable = true;
                //} else {
                //    $scope.cc.RecurringPaymentEnable = false;
                //}
            };
            var getAddressTypeList = function () {
                API.get("/Values/GetAddressType").then(function (data) {
                    $scope.addressTypeList = data;
                    var tempAddressId = global.getMatchedPropertyByProperty($scope.addressTypeList, 'Value', 'Billing', 'Id');
                    $scope._newAddress.AddressTypeId = (tempAddressId) ? tempAddressId : '';
                });
            };
            $scope._saveAddress = function () {
                if ($scope._newAddress.PhoneNumber) {
                    $scope._newAddress.PhoneNumber = global.removeSpecialCharsFromNumber($scope._newAddress.PhoneNumber);
                }
                API.post("/Profile/SaveUserAddress", JSON.stringify($scope._newAddress)).then(function (data) {
                    getAddressList(false);
                    $scope.cc.BillingAddressId = data.Data;
                    global.slideModalShow('#addressSlider', '.page-header', 'M');
                }, function (errRes) {
                    getAddressList(false);
                });
            };
            // end Address section
            $scope._orgNameGroupList = [];
            $scope._listOfDueMembershipFee = [];
            var groupOrg = function (data) {
                $scope._listOfDueMembershipFee = data;
                $scope._orgNameGroupList = [];
                var _tempList = [];
                var _dueMembershipData = [];
                _dueMembershipData = data;
                for (var i = 0; i < _dueMembershipData.length; i++) {
                    if (_tempList.indexOf(_dueMembershipData[i].OrganizationName) < 0) {
                        var orgName = _dueMembershipData[i].OrganizationName;
                        _tempList.push(orgName);
                    }
                };
                $scope._orgNameGroupList = _tempList;
            };
            $scope.getCurrentOrganizationData = function (orgName) {
                try {
                    var data = global.getMatchedListByProperty($scope._listOfDueMembershipFee, 'OrganizationName', orgName);
                    return data;
                } catch (e) {
                    return [];
                }
            };
            window.onhashchange = function (e) {
                $timeout(function () {
                    if ($scope._totalPadingAmount > 0) {
                        $('.ppn-float-notification').show();
                    }
                }, 100);
            };
        }]);

})(angular.module('PlayerModuleSPA'));