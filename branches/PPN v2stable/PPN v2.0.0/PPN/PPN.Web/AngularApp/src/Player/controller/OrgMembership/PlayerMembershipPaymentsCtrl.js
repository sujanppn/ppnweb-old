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
                                if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                    field = e.data.sort[0].field;
                                    dir = e.data.sort[0].dir;
                                }
                                $scope.filterOptions = {
                                    //  OrganizationId: _orgId,
                                    PageNumber: e.data.page,
                                    PageSize: e.data.pageSize,
                                    BillState: 'paid',
                                    ShowAll: 0,
                                    UserId: 0
                                };
                                $scope._paidPaymentList = [];
                                if (_isParent)
                                    $scope.filterOptions.UserId = _selectedChildUserId;
                                API.getWithParams('/OrgMembership/OrgMembershipBillPlayer', $scope.filterOptions, true).then(function (data) {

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
                            width: 160
                        },
                        {
                            title: "Membership Fee",
                            field: "MembershipFee",
                            width: 60
                        },
                        {
                            title: "Paid Amount",
                            field: "PaidAmount",
                            width: 60
                        },
                        //{
                        //    title: "Transaction Fee",
                        //    field: "PaidTransactionFee",
                        //    width: 60
                        //},
                        //{
                        //    title: "CreditCard Fee",
                        //    field: "PaidCreditCardFee",
                        //    width: 60
                        //},
                        {
                            title: "Paid Date",
                            field: "PaidDate",
                            width: 55
                        },
                        {
                            title: "Paid Method",
                            field: "PaymentMethodSystemName",
                            width: 65
                        },
                        {
                            title: "Payment Status",
                            field: "PaymentStatusName",
                            width: 65
                        }

                    ]
                };
            });
            $scope.reloadMembershipPaymentRpt = function () {
                var grid = $("#rptMemberShipPaymentGrid").data("kendoGrid");
                grid.dataSource.page(1);
            };
            $scope.getPlayerPublicProfile = function (userId) {
                $scope.$broadcast('playerPublicProfile', { UserId: userId })
            };
            $scope._pendingPaymetList = [];
            $scope._totalPadingAmount = 0;
            var getOrgMembershipBillPlayer = function () {
                $scope._totalPadingAmount = 0;
                var requestModel = {};
                requestModel.BillState = 'pending';
                requestModel.ShowAll = 1;
                if (_isParent)
                    requestModel.UserId = _selectedChildUserId;
                API.getWithParams("/OrgMembership/OrgMembershipBillPlayer", requestModel, { ShowLoader: true }).then(function (data) {
                    $scope._pendingPaymetList = [];
                    $scope._orgMembershipBillIds = '';
                    if (data && data.Data) {
                        angular.copy(data.Data.OrgMembershipBill, $scope._pendingPaymetList)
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
                    SaveCreditCard: true,
                };
            }
            $scope.policies = {};
            $scope._membershipPaymentSuccess = {};
            $timeout(function () {
                init();
            }, 1000)
            $scope.isCreditCardNumberValid = false;
            $scope.onSelectedAddressChange = function () {
                initAddressForm();
                getCountryList();
                getAddressTypeList();
                if ($scope.cc.BillingAddressId == -1) {
                    global.slideModalShow('#addressSlider', '.page-header', 'M');
                }
            }
            $scope.creditCardPendingPaymentSliderCompExp = function () {
                global.slideModalMinMax('#creditCardPendingPaymentSlider', '.page-header', 'S');
            }
            $scope.creditCardPendingPaymentSliderCloseBtn = function () {
                global.slideModalShow('#creditCardPendingPaymentSlider', '.page-headercreditCardPendingPaymentSlider', 'S');
            }

            $scope.addressSliderCompExp = function () {
                global.slideModalMinMax('#addressSlider', '.page-header', 'M');
            }
            $scope.addressSliderCloseBtn = function () {
                $scope.cc.BillingAddressId = "";
                global.slideModalShow('#addressSlider', '.page-header', 'M');
            }
            $scope.validYearLookupForCC = CommonLookupService.validYearLookupForCreditCard();

            $scope._totalDueAmountPayment = function (totalDueAmt) {
                $scope.cc.TotalAmount = totalDueAmt;
                global.slideModalShow('#creditCardPendingPaymentSlider', '.page-header', 'S');
            };
            $scope._orgMembershipBillId = 0;
            $scope._paymentSliderOpen = function (item) {

                var tr = 0.00;
                var cr = 0.00;
                var totalAmt = 0.00;

                tr = Math.round(parseFloat(item.TransactionFee) * 100) / 100;
                cr = Math.round(parseFloat(item.CreditCardFee) * 100) / 100;
                totalAmt = Math.round(parseFloat(item.BillTotalAmt) * 100) / 100;

                var totalAmoutWithCcTr = (tr + cr + totalAmt);

                //$scope._membershipFeeSummary.CrFee = parseFloat((mainFee + tempTransactionFee) * 3.5 / 100) + 0.30;

                $scope._feeWithCrTrAndTotalAmt = totalAmoutWithCcTr;

                $scope.cc.TotalAmount = item.BillTotalAmt;
                $scope._orgMembershipBillId = item.OrgMembershipBillId;
                getUserCreditCardInfo();
                getAddressList(true);
                global.slideModalShow('#creditCardPendingPaymentSlider', '.page-header', 'S');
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
                global.slideModalShow('#creditCardPendingPaymentSlider', '.page-header', 'S');
            };

            $scope.getchkTermsPolicies = function (val) {
                $scope.chkTermsPolicies = val;
            };
            $scope.creditCardPayment = function () {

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
                        TotalAmount: $scope._feeWithCrTrAndTotalAmt,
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

                    if (_isParent)
                        saveObj.UserId = _selectedChildUserId;
                    API.post("/OrgMembership/OrgMembershipCreditCardPaymentPlayer", JSON.stringify(saveObj)).then(function (data) {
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
            }


            $scope.cashCheckPlayerMembershipPayment = function () {
                dialogService.showDialog('Payment Confirmation', 'Do you want to proceed with check or cash payment?')
                    .then(function () {
                        //yes
                        $scope.cc.CardName = "";

                        var sendToObj = {};
                        sendToObj.OrgMembershipBillId = $scope._orgMembershipBillId;
                        sendToObj.TotalAmount = $scope.cc.TotalAmount;

                        API.post("/OrgMembership/OrgMembershipCashCheckPaymentPlayer", JSON.stringify(sendToObj)).then(function (data) {

                        });
                        $scope.creditCardPendingPaymentSliderCloseBtn();
                        setTimeout(function () { location.reload(); }, 500);
                    }, function () {
                        //no
                    });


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
            }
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