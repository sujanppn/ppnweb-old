
(function (module) {

    module.controller('OrgBillingCtrl', ['$scope', '$http', 'API', '$compile', '$location', '$timeout', '$interval', 'CommonLookupService', 'alertService', 'dialogService', 'OrgLicenseService', 'blockUI',
    function ($scope, $http, API, $compile, $location, $timeout, $interval, CommonLookupService, alertService, dialogService, OrgLicenseService, blockUI) {

        document.title = 'Billing & Payments';
        $('.ppn-float-notification-duebill').hide();
        $timeout(function () {
            $('.ppn-float-notification-duebill').hide();
        }, 400);

        var _orgId = 0;
        $scope._orgName = "";
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = parseInt(localStorage._OrgId);
            $scope._orgName = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles).ROLELIST, "OrganizationId", _orgId, "OrganizationName");
        }

        $scope._licenseType = localStorage._LicenseType;
        


        $scope.orgBillingList = [];
        $scope.orgBill = null;

        $scope.isInvoiceTab = true;
        $scope.isPaymentTab = false;

        $scope.filterOptions = {};

        $scope._invoiceTab = function () {
            $scope.filterOptions = {};
            try { $scope.invoicesGrid.dataSource.read(); } catch (ex) { }
            $scope.isInvoiceTab = true;
            $scope.isPaymentTab = false;
        };

        $scope._paymentTab = function () {
            $scope.filterOptions = {};
            try { $scope.paymentGrid.dataSource.read(); } catch (ex) { }
            $scope.isInvoiceTab = false;
            $scope.isPaymentTab = true;
        };

        $scope._count = {
            ActivePlayer: 0,
            NewActivePlayer: 0
        };

        $scope._orgLicenseBillIds = '';

        var getCurrentOrgLicense = function () {
            API.getWithParams("/License/OrganizationActiveLicense/" + _orgId).then(function (data) {
                var data = data.Data;
                if (!data) {
                    location.assign(baseURL + "/admin-c#/licenseWizardSetup");
                } else {
                    if (data && !data.LicenseTypeLookUpName) {
                        location.assign(baseURL + "/admin-c#/licenseWizardSetup");
                    }
                }
            });
        };
        getCurrentOrgLicense();

        $scope.getActivePlayerList = function (tagType, count) {
            $scope.$broadcast('ViewOrgActivePlayerList',
                {
                    TagType: tagType,
                    Count: $scope._count.ActivePlayer
                });
        };
        $scope._totalDueAmount = 0;
        $scope._listOfTotalDueBills = [];

        var getTotalDueAmount = function () {
            var model = {};
            model.OrganizationId = _orgId;
            model.DueBillOnly = true;
            model.ShowAll = 1;
            API.getWithParams('/License/GetOrgLicenseBill', model).then(function (data) {
                $scope._totalDueAmount = 0;
                if (data && data.Data.OrgLicenseBillModel.length) {
                    $scope._listOfTotalDueBills = [];
                    $scope._listOfTotalDueBills = data.Data.OrgLicenseBillModel;

                    var listOfBillIds = [];

                    angular.forEach($scope._listOfTotalDueBills, function (item) {
                        if (item.TotalAmount && item.TotalAmount !== '0') {
                            $scope._totalDueAmount += parseFloat(item.TotalAmount);
                            listOfBillIds.push(item.BillId);
                        }
                    });
                    if (listOfBillIds && listOfBillIds.length) {
                        $scope._orgLicenseBillIds = '';
                        $scope._orgLicenseBillIds = listOfBillIds.toString();
                    }
                    $scope.billLicense.DueLicenseBill = data.Data.OrgLicenseBillModel;
                    groupLicenseTypeGroup($scope.billLicense.DueLicenseBill);
                } else {
                    $scope._licenseTypeNameList = [];
                }
            });
        }; getTotalDueAmount();

        $scope.pastDueBillDetail = [];
        $scope.currentDueBillDetail = [];
        $scope.showPastDueBillDetail = function (dueAmount) {
            if (!dueAmount || dueAmount === '0') {
                return;
            }
            API.get('/License/GetPastDueBillDetail/' + _orgId + '/0').then(function (data) {
                if (data.Data) {
                    $scope.pastDueBillDetail = data.Data;
                    global.slideModalShow('#orgPastDueBillDetailSlider', '.page-header', 'F');
                }
                else {
                    $scope.pastDueBillDetail = [];
                }
            });
        };
        $scope.showCurrentDueBillDetail = function (dueAmount) {
            if (!dueAmount || dueAmount === '0') {
                return;
            }
            else {
                API.get('/License/GetOrgLicenseBill/' + _orgId + '/0').then(function (data) {
                    if (data.Data) {
                        $scope.currentDueBillDetail = data.Data;
                        global.slideModalShow('#orgCurrentDueBillDetailSlider', '.page-header', 'F');
                    }
                    else {
                        $scope.currentDueBillDetail = [];
                    }
                });
            }
        };

        $scope.billLicense = {
            DueLicenseBill: [],
        };

        $scope._licenseTypeNameList = [];
        // $scope._listOfDueLicenseFee = [];
        var groupLicenseTypeGroup = function (data) {
            var _listOfDueLicenseFee = [];
            _listOfDueLicenseFee = data;
            $scope._licenseTypeNameList = [];
            var _tempList = [];
            for (var i = 0; i < _listOfDueLicenseFee.length; i++) {
                if (_tempList.indexOf(_listOfDueLicenseFee[i].LicenseTypeName) < 0) {
                    var licenseTypeName = _listOfDueLicenseFee[i].LicenseTypeName;
                    _tempList.push(licenseTypeName);
                }
            };
            $scope._licenseTypeNameList = _tempList;
        };

        $scope.getCurrentLicenseData = function (licenseType) {
            try {
                var data = global.getMatchedListByProperty($scope.billLicense.DueLicenseBill, 'LicenseTypeName', licenseType);
                return data;
            } catch (e) {
                return [];
            }
        };

        $scope._selectedBillItem = {};
        $scope._getInvoiceDetails = function (item) {
            $scope._selectedBillItem = item;
            API.get('/License/PPNBillInvoiceGetDetail/' + item.InvoiceNumber).then(function (data) {
                $scope._lstOfInvoiceDetails = data.Data;
                global.slideModalShow('#invoiceDetailsSlider', '.page-header', 'F');
            });

        };

        $scope.invoiceDetailsSliderCloseBtn = function () {
            global.slideModalShow('#invoiceDetailsSlider', '.page-header', 'F');
            $('#invoiceDetailsSlider.popupSlide').attr('size', '');
        };

        $scope.invoiceDetailsSliderCompExp = function () {
            global.slideModalMinMax('#invoiceDetailsSlider', '.page-header', 'F');
        };

        $scope.orgPastDueBillDetailSliderCloseBtn = function () {
            global.slideModalShow('#orgPastDueBillDetailSlider', '.page-header', 'F');
            $('#orgPastDueBillDetailSlider.popupSlide').attr('size', '');
        };

        $scope.orgPastDueBillDetailSliderCompExp = function () {
            global.slideModalMinMax('#orgPastDueBillDetailSlider', '.page-header', 'F');
        };

        $scope.orgCurrentDueBillDetailSliderCloseBtn = function () {
            global.slideModalShow('#orgCurrentDueBillDetailSlider', '.page-header', 'F');
            $('#orgCurrentDueBillDetailSlider.popupSlide').attr('size', '');
        };

        $scope.orgCurrentDueBillDetailSliderCompExp = function () {
            global.slideModalMinMax('#orgCurrentDueBillDetailSlider', '.page-header', 'F');
        };

        $scope._reloadGridPaymentHistory = function () {
           // try { $scope.paymentGrid.dataSource.read(); } catch (e) { console.log(e); }
            var grid = $("#paymentGridDtl").data("kendoGrid");
            grid.dataSource.page(1);
        };

        $scope._selectedPaymentItem = {};
        $scope._getPaymentDetails = function (item) {
            $scope._selectedPaymentItem = item;
            API.get('/License/BillPaymentGetDetail/' + item.BillPaymentId).then(function (data) {
                $scope._lstOfPaymentDetails = data.Data;
                global.slideModalShow('#PaymentDetailsSlider', '.page-header', 'F');
            });
        };

        $scope.downloadPdf = function (item) {


        };

        $scope.downloadPdf = function (item) {
            var downloadBlockUI = blockUI.instances.get('downloadBlockUI');
            var filename = 'Invoice.pdf';
            downloadBlockUI.start('downloading....');
            $http({
                method: 'GET',
                cache: false,
                url: apiURL + "/License/OrgLicenseBillInvoiceDownload/" + item.BillId,
                responseType: 'arraybuffer',
                headers: {
                    'Content-Type': 'application/json; charset=utf-8'
                }

            }).success(function (data, status) {
                console.log(data);

                var contentType = 'application/octet-stream';
                var success = false;
                try {

                    if (typeof Blob !== "function") {
                        console.log("Bob !function");
                    }
                    console.log(data);
                    var blob = new Blob([data], { type: contentType });
                    if (navigator.msSaveBlob)
                        navigator.msSaveBlob(blob, filename);
                    else {
                        // Try using other saveBlob implementations, if available
                        var saveBlob = navigator.webkitSaveBlob || navigator.mozSaveBlob || navigator.saveBlob;
                        if (saveBlob === undefined) throw "Not supported";
                        saveBlob(blob, filename);
                    }
                    downloadBlockUI.stop();
                    success = true;
                } catch (ex) {
                    console.log("Method failed with the following exception:");
                    console.log(ex);
                    downloadBlockUI.stop();
                }
                if (!success) {

                    var urlCreator = window.URL || window.webkitURL || window.mozURL || window.msURL;
                    if (urlCreator) {
                        // Try to use a download link
                        var link = document.createElement('a');
                        if ('download' in link) {
                            // Try to simulate a click
                            try {
                                // Prepare a  URL
                                var blob = new Blob([data], { type: contentType });
                                var url = urlCreator.createObjectURL(blob);
                                link.setAttribute('href', url);
                                // Set the download attribute (Supported in Chrome 14+ / Firefox 20+)
                                link.setAttribute("download", filename);
                                // Simulate clicking the download link
                                var event = document.createEvent('MouseEvents');
                                event.initMouseEvent('click', true, true, window, 1, 0, 0, 0, 0, false, false, false, false, 0, null);
                                link.dispatchEvent(event);
                                success = true;
                                downloadBlockUI.stop();
                            } catch (ex) {
                                console.log("Download link method with simulated click failed with the following exception msg:");
                                console.log(ex);
                                downloadBlockUI.stop();
                            }
                        }

                        if (!success) {
                            // Fallback to window.location method
                            try {
                                var blob = new Blob([data.buffer], { type: 'application/zip' })
                                var url = urlCreator.createObjectURL(blob);
                                window.location = url;
                                success = true;
                                console.log('safari browser does not support download');
                                var link = document.createElement('link');
                                link.href = url;
                                downloadBlockUI.stop();
                            } catch (ex) {
                                console.log("Download link method with window.location failed with the following exception:");
                                console.log(ex);
                                downloadBlockUI.stop();
                            }
                        }
                    }
                }
                if (!success) {
                    // Fallback to window.open method
                    console.log("No methods worked for saving the arraybuffer, using last resort window.open");
                    downloadBlockUI.stop();
                    window.open(baseURL, '_blank', '');
                }
            }).error(function (data, status) {
                console.log("Request failed with status: " + status);
                downloadBlockUI.stop();
            });
        };

        $scope.searchFilter = {
            Amount: '',
            FromDate: '',
            ToDate: '',
        };

        //Payment History
        $timeout(function () {
            $scope.paymentGridOptions = {
                dataSource: {
                    schema: {
                        data: function (data) {
                            return data["OrgLicensePaymentModel"] || [];
                        },
                        total: function (data) {
                            if (data && data.Pagination) {
                                return data["Pagination"].TotalRecords || 0;

                            } else {
                                return 0;
                            }
                        }
                    },
                    transport: {
                        read: function (e) {
                            var filterOptions = {
                                FromDate: $scope.searchFilter.FromDate ? $scope.searchFilter.FromDate : null,
                                ToDate: $scope.searchFilter.ToDate ? $scope.searchFilter.ToDate : null,
                                OrganizationId: _orgId,
                                //  BillType: "ALL", //ALL,RENEW,EXCEED
                                //   DueBillOnly: true,
                                //PaidBillOnly: true,
                                Amount: $scope.searchFilter.Amount > 0 ? $scope.searchFilter.Amount : null,
                                Page: e.data.page,
                                PageSize: e.data.pageSize,
                                ShowAll: 0,
                                Field: '',
                                Dir: ''
                            };
                            API.getWithParams('/License/OrgLicensePaymentGet', filterOptions).then(function (data) {
                                if (data !== undefined && data !== null) {
                                    if (data && data.Data && data.Data.OrgLicensePaymentModel.length > 0) {
                                        $('#paymentGridShowHide').show();
                                    } else {
                                        $('#paymentGridShowHide').hide();
                                    }
                                    e.success(data["Data"]);
                                }
                                else {
                                    e.success([{ OrgLicensePaymentModel: [], Pagination: { TotalRecords: 0 } }]);
                                }

                            }, function (err) {
                                console.log(err);
                                e.success([{ OrgLicensePaymentModel: [], Pagination: { TotalRecords: 0 } }]);
                            });
                        }
                    },
                    pageSize: 10,
                    serverPaging: true,
                    serverSorting: false
                },
                rowTemplate: kendo.template($("#paymentGridRowTemplate").html()),
                sortable: true,
                noRecords: true,
                messages: {
                    noRecords: "No payments"
                },
                pageable: {
                    pageSize: 10,
                    pageSizes: [10, 25, 50],
                    refresh: true,
                    messages: {
                        itemsPerPage: ""
                    }
                },
                columns: [
                    {
                        title: "Invoice Number",
                        field: "BillId",
                        width: 120
                    }, {
                        title: "Payment Date",
                        field: "PaidDate",
                        width: 120
                    }, {
                        title: "Paid Amount ($)",
                        field: "PaidAmount",
                        width: 120
                    }, {
                        title: "Payment Method",
                        field: "PaymentMethodSystemName",
                        width: 120
                    },
                    {
                        title: "Credit Card",
                        field: "MaskedCreditCardNumber",
                        width: 120
                    },
                    {
                        title: "Payment Status",
                        field: "PaymentStatusName",
                        width: 120
                    },
                    {
                        title: "Refund Amount",
                        field: "RefundedAmount",
                        width: 100
                    },
                    {
                        title: "Remarks",
                        field: "RefundRemarks",
                        width: 100
                    },
                    {
                        title: "Payment By",
                        field: "PaidByName",
                        width: 120
                    }
                ]
            };
        });

       
        // invoiceGridRowTemplate
        $timeout(function () {
            $scope.invoiceGridOptions = {
                dataSource: {
                    schema: {
                        data: function (data) {
                            return data["OrgLicenseBillModel"] || [];
                        },
                        total: function (data) {
                            if (data && data.Pagination) {
                                return data["Pagination"].TotalRecords || 0;

                            } else {
                                return 0;
                            }
                        }
                    },
                    transport: {
                        read: function (e) {
                            var filterOptions = {
                                FromDate:$scope.searchFilter.FromDate?$scope.searchFilter.FromDate:null,
                                ToDate: $scope.searchFilter.ToDate?$scope.searchFilter.ToDate:null,
                                Amount: $scope.searchFilter.Amount > 0 ? $scope.searchFilter.Amount : null,
                                OrganizationId: _orgId,
                                DueBillOnly: false,
                                Page: e.data.page,
                                PageSize: e.data.pageSize,
                                ShowAll: 0,
                                Field: '',
                                Dir: ''
                            };
                            API.getWithParams('/License/GetOrgLicenseBill', filterOptions).then(function (data) {
                               // console.log(JSON.stringify(data));
                                if (data !== undefined && data !== null) {
                                    e.success(data["Data"]);
                                }
                                else {
                                    e.success([{ OrgLicenseBillModel: [], Pagination: { TotalRecords: 0 } }]);
                                }
                            }, function (err) {
                                //console.log(err);
                                e.success([{ OrgLicenseBillModel: [], Pagination: { TotalRecords: 0 } }]);
                            });
                        }
                    },
                    pageSize: 10,
                    serverPaging: true,
                    serverSorting: false
                },
                rowTemplate: kendo.template($("#invoiceGridRowTemplate").html()),
                sortable: true,
                noRecords: true,
                messages: {
                    noRecords: "No Invoices"
                },
                pageable: {
                    pageSize: 10,
                    pageSizes: [10, 25, 50],
                    refresh: true,
                    messages: {
                        itemsPerPage: ""
                    }
                },
                columns: [
                    {
                        title: "Invoice Number",
                        field: "BillId",
                        width: 100
                    },
                     {
                         title: "Invoice From",
                         field: "BillFromDate",
                         width: 100
                     },
                      {
                          title: "Invoice To",
                          field: "BillToDate",
                          width: 100
                      },
                    {
                        title: "Organization Name",
                        field: "OrganizationName",
                        width: 100
                    },
                    {
                        title: "License Type",
                        field: "LicenseTypeName",
                        width: 100
                    },
                    {
                        title: "Total Amount ($)",
                        field: "TotalAmount",
                        width: 100
                    },
                ]
            };
        });

        $scope.invoiceGridReload = function () {
            var grid = $("#invoiceGridDtl").data("kendoGrid");
            grid.dataSource.page(1);
        };


        //payment process
        var interval, timerSeconds, fnPaymentTimer;
        //$scope._ccInfo = {};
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
        }

        $timeout(function () {
            init();
        }, 1000)

        $scope.isCreditCardNumberValid = false;

        $scope.creditCardPayment = function () {

            //if (confirm("Do you want to proceed with the payment?")) {
            //    var saveObj = {
            //        OrganizationId: _orgId,
            //        TotalAmount: ($scope.cc.TotalAmount > 0) ? $scope.cc.TotalAmount : 0,
            //        Remarks: "",
            //        PaymentMethodSystemName: "",
            //        CardType: "",
            //        CardName: $scope.cc.CardName,
            //        BillingAddressId: $scope.cc.BillingAddressId,
            //        CreditCardNumber: ($scope.isCreditCardNumberValid) ? $scope.cc.CreditCardNumber : "",
            //        CardCvv2: $scope.cc.CardCvv2,
            //        CardExpirationMonth: $scope.cc.CardExpirationMonth,
            //        CardExpirationYear: $scope.cc.CardExpirationYear
            //    };
            //    API.post("/License/BillPaymentUpdate", JSON.stringify(saveObj)).then(function (data) {
            //        alert("Thank you for your payment.");
            //        global.slideModalShow('#creditCardInfoSlider', '.page-header', 'S');
            //        init();
            //        setTimeout(function () { location.reload(); }, 500);
            //    });
            //}

            dialogService.showDialog('Payment Confirmation', 'Do you want to proceed with the payment?')
            .then(function () {
                //yes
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
            });
        }

        $scope.onSelectedAddressChange = function () {
            if ($scope.cc.BillingAddressId == -1) {
                global.slideModalShow('#addressSlider', '.page-header', 'M');
            }
        }

        $scope.creditCardInfoLicenseSliderCompExp = function () {
            global.slideModalMinMax('#creditCardInfoLicenseSlider', '.page-header', 'S');
        }

        $scope.creditCardInfoLicenseSliderCloseBtn = function () {
            global.slideModalShow('#creditCardInfoLicenseSlider', '.page-header', 'S');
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
            var item = {};
            item.TotalAmount = totalDueAmt;
            item.BillId = $scope._orgLicenseBillIds;
            $scope._paymentSliderOpen(item);
        };

        $scope._paymentSliderOpen = function (item) {
            //getAddressList(true);
            $scope._orgLicenseBillIds = '';
            $scope.cc.TotalAmount = item.TotalAmount;
            $scope._orgLicenseBillIds = item.BillId;
            $scope.cc.SaveCreditCard = true;
            getUserCreditCardInfo();
            global.slideModalShow('#creditCardInfoLicenseSlider', '.page-header', 'S');
        };
        $scope._invoiceDetails = {};
        $scope._packageList = {};
        $scope._orgDetails = {};
        $scope._invoiceDetailSliderOpen = function (item) {
            API.get('/License/OrgLicenseBillInvoiceDetail/' + item.BillId, { ShowLoader: true }).then(function (data) {
                if (data && data.Data) {
                    $scope._invoiceDetails = data.Data.OrgLicenseBillDetail;
                    $scope._packageList = data.Data.OrgLicensePackageList;
                    global.slideModalShow('#invoiceDetailSlider', '.page-header', 'F');
                }
            }, function (error) {
                console.log(error);
            });
        };

        $scope._invoiceDetailFromPayment = function (billId) {
            API.get('/License/OrgLicenseBillInvoiceDetail/' + billId, { ShowLoader: true }).then(function (data) {
                if (data && data.Data) {
                    $scope._invoiceDetails = data.Data.OrgLicenseBillDetail;
                    $scope._packageList = data.Data.OrgLicensePackageList;
                    global.slideModalShow('#invoiceDetailSlider', '.page-header', 'F');
                }
            }, function (error) {
                console.log(error);
            });
        };


        $scope._invoiceDetailSliderCloseBtn = function () {
            global.slideModalShow('#invoiceDetailSlider', '.page-header', 'F');
        };

        $scope._licenseBillPaymentSuccess = {};

        $scope.getchkTermsPolicies = function (val) {
            $scope.chkTermsPolicies = val;
        };

        $scope.creditCardPaymentLicense = function () {

            //if (!$scope.chkTermsPolicies) {
            //    alert('Please accept terms & policies ');
            //    return;
            //}
            //if (confirm("Do you want to proceed with the payment?")) {
            //    var saveObj = {
            //        OrganizationId: _orgId,
            //        TotalAmount: ($scope.cc.TotalAmount > 0) ? $scope.cc.TotalAmount : 0,
            //        Remarks: "",
            //        PaymentMethodSystemName: "",
            //        CardType: "",
            //        CardName: $scope.cc.CardName,
            //        BillingAddressId: $scope.cc.BillingAddressId,
            //        CreditCardNumber: $scope.cc.CreditCardNumber,
            //        CardCvv2: $scope.cc.CardCvv2,
            //        CardExpirationMonth: $scope.cc.CardExpirationMonth,
            //        CardExpirationYear: $scope.cc.CardExpirationYear,
            //        OrgLicenseBillIds: $scope._orgLicenseBillIds,
            //        CardId: ($scope._showCreditCardInfo) ? $scope._ccInfo.Id : '',
            //        SaveCreditCard: true,
            //    };

            //    API.post("/License/OrgLicenseBillPayment", JSON.stringify(saveObj)).then(function (data) {
            //        getTotalDueAmount();
            //        $scope._reloadGrid();
            //        init();
            //        global.slideModalShow('#creditCardInfoLicenseSlider', '.page-header', 'S');
            //        if (data.Data) {
            //            $scope._licenseBillPaymentSuccess = data.Data;
            //            global.slideModalShow('#licenseBillPaymentSuccessSlider', '.page-header', 'S');
            //        }
            //    });
            //}

            if (!$scope.chkTermsPolicies) {
                alertService.showDialog("Terms & Conditions", "Please accept terms & conditions to proceed.")
                .then(function () {
                });
                return;
            }

            dialogService.showDialog('Payment Confirmation', 'Do you want to proceed with the payment?')
          .then(function () {
              //yes
              var saveObj = {
                  OrganizationId: _orgId,
                  TotalAmount: ($scope.cc.TotalAmount > 0) ? $scope.cc.TotalAmount : 0,
                  Remarks: "",
                  PaymentMethodSystemName: "",
                  CardType: "",
                  CardName: $scope.cc.CardName,
                  BillingAddressId: $scope.cc.BillingAddressId,
                  CreditCardNumber: $scope.cc.CreditCardNumber,
                  CardCvv2: $scope.cc.CardCvv2,
                  CardExpirationMonth: $scope.cc.CardExpirationMonth,
                  CardExpirationYear: $scope.cc.CardExpirationYear,
                  OrgLicenseBillIds: $scope._orgLicenseBillIds,
                  //CardId: ($scope._showCreditCardInfo) ? $scope._ccInfo.Id : '',
                  CardId: ($scope._showCreditCardInfo) ? $scope.selectedCC.CardId : '',
                  SaveCreditCard: true,
                  IsTeamLicenseBillPayment: ($scope._licenseType == "teamlicense") ? true : false
              };
             
              API.post("/License/OrgLicenseBillPayment", JSON.stringify(saveObj)).then(function (data) {
                  getTotalDueAmount();
                  $scope._reloadGridPaymentHistory();
                  init();
                  global.slideModalShow('#creditCardInfoLicenseSlider', '.page-header', 'S');
                  if (data.Data) {
                      $scope._licenseBillPaymentSuccess = data.Data;
                      global.slideModalShow('#licenseBillPaymentSuccessSlider', '.page-header', 'S');
                  }
                  //OrgLicenseService.orgLicenseReload({ Reload: true });
              });
          });
        };

        $scope.licenseBillPaymentSuccessSliderCloseBtn = function () {
            OrgLicenseService.orgLicenseReload({ Reload: true });
            global.slideModalShow('#licenseBillPaymentSuccessSlider', '.page-header', 'S');
        };

        $scope._orgCardList = [];
        $scope.selectedCC = {
            CardId: ""
        };

        var getUserCreditCardInfo = function () {

            if ($scope._licenseType == "teamlicense") {
                API.get("/License/CardNumberGet/").then(function (data) {
                    if (data.Data) {
                        $scope._orgCardListTemp = [];
                        $scope._orgCardList[0] = data.Data;

                        $scope.selectedCC.CardId = data.Data.Id;
                        $scope._showCreditCardInfo = true;
                    }
                    else {
                        $scope._showCreditCardInfo = false;
                        getAddressList(true);
                    }
                });
            }
            else {
                API.get("/License/OrgCardNumberGet/" + _orgId).then(function (data) {
                    if (data.Data && data.Data.length) {
                        $scope._orgCardList = data.Data;
                        $scope.selectedCC.CardId = OrgLicenseService.getPrimaryCreditCard(data.Data).Id;
                        $scope._showCreditCardInfo = true;
                    }
                    else {
                        $scope._showCreditCardInfo = false;
                        getAddressList(true);
                    }
                });
            }
            
        }

        //var getUserCreditCardInfo = function () {
        //    API.get("/License/OrgCardNumberGet/" + _orgId).then(function (data) {
        //        if (data.Data && data.Data.length) {
        //            if (data.Data[0].CardExpirationMonth) {
        //                data.Data[0].CardExpirationMonthName = data.Data[0].CardExpirationMonth; //global.getMatchedPropertyByProperty(mapMonths, "Id", data.Data.CardExpirationMonth, "Value");
        //            }
        //            if (data.Data[0].CardExpirationYear) {
        //                data.Data[0].CardExpirationFullYear = data.Data[0].CardExpirationYear; //(new Date()).getFullYear().toString().substring(0, 2) + data.Data.CardExpirationYear;
        //            }
        //            $scope._ccInfo = data.Data[0];
        //            $scope._showCreditCardInfo = true;
        //        }
        //        else {
        //            $scope._ccInfo = null;
        //            $scope._showCreditCardInfo = false;
        //            getAddressList(true);
        //        }
        //    });
        //}

        $scope.showHideCreditCardBtn = function () {
            getAddressList(true);
            $scope.cc.SaveCreditCard = true;
            $scope._showCreditCardInfo = !$scope._showCreditCardInfo;
        }

        $scope.payWithPreviousCC = function () {
            $scope.cc.SaveCreditCard = true;
            $scope._showCreditCardInfo = !$scope._showCreditCardInfo;
        };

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
            OrganizationId: _orgId
        };

        var initNewAddress = function () {
            $scope._newAddress = {
                AddressId: 0,
                StreetNumber: '',
                StreetAddress: '',
                ApartmentSuite: '',
                City: '',
                StateProvince: ($scope.stateList.length > 0) ? $scope.stateList[0].Id : '',
                ZipPostalCode: '',
                Country: ($scope.countryList.length > 0) ? $scope.countryList[0].Id : '',
                AddressTypeId: '',
                AddressType: '',
                FirstName: "",
                LastName: "",
                PhoneNumber: "",
                Email: "",
                OrganizationId: _orgId
            };
            getAddressTypeList();
        }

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
                //if ($scope.addressList.length === 1) {
                //    global.slideModalShow('#addressSlider', '.page-header', 'M');
                //}
                if (init && $scope.addressList.length !== 1) {
                    $scope.cc.BillingAddressId = $scope.addressList[0].Id;
                }
            });
        }
        // getAddressList(true);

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
                initNewAddress();
            });
        }

        // end Address section

        $scope.PaymentDetailsSliderCloseBtn = function () {
            global.slideModalShow('#PaymentDetailsSlider', '.page-header', 'F');
            $('#PaymentDetailsSlider.popupSlide').attr('size', '');
        };

        $scope.PaymentDetailsSliderCompExp = function () {
            global.slideModalMinMax('#PaymentDetailsSlider', '.page-header', 'F');
        };

        $scope.payNow = function (amt) {
            if (amt) {
                $scope.$broadcast('openCreditCardSlider', { TotalAmount: amt });
            }
            else {
                $scope.$broadcast('openCreditCardSlider');
            }
        }

        $scope.backToOrgLicense = function () {
            $location.url('license');
        }

        $scope.downloadInvoicePdf = function () {
            var pdf = new jsPDF('l', 'pt', 'a4');

            //top header with light grey background
            pdf.setFillColor(232, 232, 232);
            pdf.rect(30, 60, 780, 50, 'F');


            //top header texts

            pdf.setFontType("normal");
            pdf.setFontSize(11);
            pdf.setTextColor(120, 117, 117);
            pdf.text("Invoice Date : " + moment.utc($scope._selectedBillItem.InvoiceDate).format("MMM DD, YYYY"), 40, 80);
            pdf.setFontType("normal");
            pdf.setFontSize(11);
            pdf.setTextColor(120, 117, 117);
            pdf.text("Invoice Number : " + $scope._selectedBillItem.InvoiceNumber, 40, 95);


            //Billing summary box header

            pdf.setFillColor(255, 140, 33);
            pdf.rect(30, 130, 200, 30, 'F');

            pdf.setFontType("bold");
            pdf.setFontSize(14);
            pdf.setTextColor(255, 255, 255);
            pdf.text("Billing Summary", 40, 150);

            //Item Description box header

            pdf.setFillColor(255, 140, 33);
            pdf.rect(240, 130, 380, 30, 'F');

            pdf.setFontType("bold");
            pdf.setFontSize(14);
            pdf.setTextColor(255, 255, 255);
            pdf.text("Item Description", 250, 150);

            //Amount box header

            pdf.setFillColor(255, 140, 33);
            pdf.rect(620, 130, 190, 30, 'F');

            pdf.setFontType("bold");
            pdf.setFontSize(14);
            pdf.setTextColor(255, 255, 255);
            pdf.text("Amount", 630, 150);

            //Billing summary box body

            pdf.setFillColor(232, 232, 232);
            pdf.rect(30, 170, 200, 250, 'F');

            // Item Description box body

            pdf.setFillColor(232, 232, 232);
            pdf.rect(240, 170, 380, 190, 'F');

            // Amount box body

            pdf.setFillColor(232, 232, 232);
            pdf.rect(620, 170, 190, 190, 'F');

            // total summary box body

            pdf.setDrawColor(232, 232, 232);
            pdf.rect(240, 370, 570, 50, 'S');


            //Billing summary items

            pdf.setFontType("bold");
            pdf.setFontSize(13);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Bill Type", 40, 190);

            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text($scope._selectedBillItem.BillType, 40, 208);

            pdf.setFontType("bold");
            pdf.setFontSize(13);
            pdf.setTextColor(132, 119, 119);
            pdf.text("License Type", 40, 235);

            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text($scope._selectedBillItem.LicenseTypeName, 40, 253);

            pdf.setFontType("normal");
            pdf.setFontSize(11);
            pdf.setTextColor(100, 100, 100);
            pdf.text("(" + $scope._selectedBillItem.LicenseSubTypeName + ")", 40, 268);


            pdf.setFontType("bold");
            pdf.setFontSize(13);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Remarks", 40, 295);

            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text($scope._selectedBillItem.Remarks, 40, 313);

            if ($scope._selectedBillItem.PaymentDate) {
                $scope.paymentDatePdf = moment.utc($scope._selectedBillItem.PaidDate).format("MMM DD, YYYY");
            } else {
                $scope.paymentDatePdf = "Not paid";
            }

            pdf.setFontType("bold");
            pdf.setFontSize(13);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Payment Date", 40, 340);

            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text($scope.paymentDatePdf, 40, 358);

            //item description body items
            //pdf.rect(240, 220, 380, 100, 'F');

            pdf.setFontType("bold");
            pdf.setFontSize(13);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Your Bill Payments", 250, 190);

            var itemYCord = 210;


            $.each($scope._lstOfInvoiceDetails, function (i, val) {
                var pdfQnt = val.Quantity
                if (pdfQnt > 0) {
                    pdfQnt = "(" + pdfQnt + ")";
                }
                else {
                    pdfQnt = '';
                }
                pdf.setFontType("normal");
                pdf.setFontSize(12);
                pdf.setTextColor(100, 100, 100);
                pdf.text(val.ItemName + ' ' + pdfQnt + ' ', 250, itemYCord);

                pdf.setFontType("normal");
                pdf.setFontSize(12);
                pdf.setTextColor(100, 100, 100);
                pdf.text("$ " + val.TotalAmt.toString(), 630, itemYCord);
                itemYCord += 15;
            })

            //total summary

            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Total Amount", 250, 390);


            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("$ " + $scope._selectedBillItem.TotalAmount, 630, 390);

            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Due Date", 250, 408);


            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text(moment.utc($scope._selectedBillItem.DueDate).format("MMM DD, YYYY"), 630, 408);


            // powered by PPN

            var pLogo = globalImg.ppn64BaseLogo;
            //powered by
            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("Powered by : : Peak Performance Network", 530, 530);

            pdf.addImage(pLogo, 'JPEG', 765, 508, 40, 40);



            pdf.save('MyBill.pdf');

        }

        $scope.downloadPaymentPdf = function () {
            var pdf = new jsPDF('l', 'pt', 'a4');

            //top header with light grey background
            pdf.setFillColor(232, 232, 232);
            pdf.rect(30, 60, 780, 50, 'F');

            //top header texts

            pdf.setFontType("normal");
            pdf.setFontSize(11);
            pdf.setTextColor(120, 117, 117);

            pdf.text("Payment Date : " + moment.utc($scope._selectedPaymentItem.PaidDate).format("MMM DD, YYYY"), 40, 80);

            pdf.setFontType("normal");
            pdf.setFontSize(11);
            pdf.setTextColor(120, 117, 117);
            pdf.text("Paid By : " + $scope._selectedPaymentItem.PaidByFullName, 40, 95);


            //Billing summary box header

            pdf.setFillColor(255, 140, 33);
            pdf.rect(30, 130, 200, 30, 'F');

            pdf.setFontType("bold");
            pdf.setFontSize(14);
            pdf.setTextColor(255, 255, 255);
            pdf.text("Payment Summary", 40, 150);

            //Item Description box header

            pdf.setFillColor(255, 140, 33);
            pdf.rect(240, 130, 380, 30, 'F');

            pdf.setFontType("bold");
            pdf.setFontSize(14);
            pdf.setTextColor(255, 255, 255);
            pdf.text("Item Description", 250, 150);

            //Amount box header

            pdf.setFillColor(255, 140, 33);
            pdf.rect(620, 130, 190, 30, 'F');

            pdf.setFontType("bold");
            pdf.setFontSize(14);
            pdf.setTextColor(255, 255, 255);
            pdf.text("Amount", 630, 150);

            //Billing summary box body

            pdf.setFillColor(232, 232, 232);
            pdf.rect(30, 170, 200, 250, 'F');

            // Item Description box body

            pdf.setFillColor(232, 232, 232);
            pdf.rect(240, 170, 380, 190, 'F');

            // Amount box body

            pdf.setFillColor(232, 232, 232);
            pdf.rect(620, 170, 190, 190, 'F');

            // total summary box body

            pdf.setDrawColor(232, 232, 232);
            pdf.rect(240, 370, 570, 50, 'S');


            //Billing summary items

            pdf.setFontType("bold");
            pdf.setFontSize(13);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Payment Date", 40, 190);


            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text(moment.utc($scope._selectedPaymentItem.PaidDate).format("MMM DD, YYYY"), 40, 208);

            //item description body items

            pdf.setFontType("bold");
            pdf.setFontSize(13);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Your Bill Payments", 250, 190);

            var itemYCord = 210;

            $.each($scope._lstOfPaymentDetails, function (i, val) {
                var pdfBillType = val.BillType,
                    pdfBillId = val.BillId;

                if (pdfBillType !== '' && pdfBillType !== null) {
                    pdfBillType = "(" + pdfBillType + ")";
                }
                else {
                    pdfBillType = '';
                }

                if (pdfBillId !== '' && pdfBillId !== null) {
                    pdfBillId = "(" + pdfBillId + ")";
                }
                else {
                    pdfBillId = '';
                }
                pdf.setFontType("normal");
                pdf.setFontSize(12);
                pdf.setTextColor(100, 100, 100);
                pdf.text("Bill Number : " + pdfBillId + ' ' + pdfBillType + ' ', 250, itemYCord);

                pdf.setFontType("normal");
                pdf.setFontSize(12);
                pdf.setTextColor(100, 100, 100);
                pdf.text("$ " + val.PaidAmount, 630, itemYCord);
                itemYCord += 15;
            })

            //total summary

            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Total Amount", 250, 390);


            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("$ " + $scope._selectedPaymentItem.TotalAmount.toString(), 630, 390);


            // powered by PPN

            var pLogo = globalImg.ppn64BaseLogo;
            //powered by
            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("Powered by : : Peak Performance Network", 530, 530);

            pdf.addImage(pLogo, 'JPEG', 765, 508, 40, 40);

            pdf.save('MyBill.pdf');

        }

        $scope.invoiceDetailPrint = function () {
            window.print();
        }

        $scope.downloadCurrentDuePdf = function () {
            var pdf = new jsPDF('l', 'pt', 'a4');

            //top header with light grey background
            pdf.setFillColor(232, 232, 232);
            pdf.rect(30, 60, 780, 60, 'F');


            //top header texts

            pdf.setFontType("normal");
            pdf.setFontSize(11);
            pdf.setTextColor(120, 117, 117);
            pdf.text("Invoice Date : " + moment.utc($scope.orgBill.InvoiceDate).format("MMM DD, YYYY"), 40, 80);

            pdf.setFontType("normal");
            pdf.setFontSize(11);
            pdf.setTextColor(120, 117, 117);
            pdf.text("Invoice Number : " + $scope.orgBill.InvoiceNumber, 40, 95);

            pdf.setFontType("normal");
            pdf.setFontSize(11);
            pdf.setTextColor(120, 117, 117);
            pdf.text("Account Holder : " + $scope.orgBill.OrganizationName, 40, 110);

            //Billing summary box header

            pdf.setFillColor(255, 140, 33);
            pdf.rect(30, 130, 200, 30, 'F');

            pdf.setFontType("bold");
            pdf.setFontSize(14);
            pdf.setTextColor(255, 255, 255);
            pdf.text("Billing Summary", 40, 150);

            //Item Description box header

            pdf.setFillColor(255, 140, 33);
            pdf.rect(240, 130, 380, 30, 'F');

            pdf.setFontType("bold");
            pdf.setFontSize(14);
            pdf.setTextColor(255, 255, 255);
            pdf.text("Item Description", 250, 150);

            //Amount box header

            pdf.setFillColor(255, 140, 33);
            pdf.rect(620, 130, 190, 30, 'F');

            pdf.setFontType("bold");
            pdf.setFontSize(14);
            pdf.setTextColor(255, 255, 255);
            pdf.text("Amount", 630, 150);

            //Billing summary box body

            pdf.setFillColor(232, 232, 232);
            pdf.rect(30, 170, 200, 260, 'F');

            // Item Description box body

            pdf.setFillColor(232, 232, 232);
            pdf.rect(240, 170, 380, 190, 'F');

            // Amount box body

            pdf.setFillColor(232, 232, 232);
            pdf.rect(620, 170, 190, 190, 'F');

            // total summary box body

            pdf.setDrawColor(232, 232, 232);
            pdf.rect(240, 370, 570, 60, 'S');


            //Billing summary items


            pdf.setFontType("bold");
            pdf.setFontSize(13);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Billing Period", 40, 190);

            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text(moment.utc($scope.orgBill.BillFromDate).format("MMM DD, YYYY") + " - " + moment.utc($scope.orgBill.BillToDate).format("MMM DD, YYYY"), 40, 208);


            //item description body items


            pdf.setFontType("bold");
            pdf.setFontSize(13);
            pdf.setTextColor(132, 119, 119);
            pdf.text("Your Current Bill", 250, 190);

            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("Monthly charges (" + $scope.orgBill.NumberOfPlayers + " players)", 250, 208);

            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("$ " + $scope.orgBill.LicenseCharge, 630, 208);

            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("Players activated (" + $scope.orgBill.ActivatedPlayers + ")", 250, 226);

            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("$ " + $scope.orgBill.ActivationCharge, 630, 226);


            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("Taxes", 250, 244);

            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("$ " + $scope.orgBill.TotalVat, 630, 244);


            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("Total current charges", 250, 262);

            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("$ " + $scope.orgBill.CurrentBalance, 630, 262);

            //total summary


            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("Adjustments", 250, 390);

            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("$ " + $scope.orgBill.AdvanceAmount, 630, 390);


            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("Total balance", 250, 405);

            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("$ " + $scope.orgBill.TotalDueBalance, 630, 405);


            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("Total balance due by", 250, 420);

            pdf.setFontType("bold");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text(moment.utc($scope.orgBill.DueDate).format("MMM DD, YYYY"), 630, 420);

            // powered by PPN

            var pLogo = globalImg.ppn64BaseLogo;
            //powered by
            pdf.setFontType("normal");
            pdf.setFontSize(12);
            pdf.setTextColor(100, 100, 100);
            pdf.text("Powered by : : Peak Performance Network", 530, 530);
            pdf.addImage(pLogo, 'JPEG', 765, 508, 40, 40);
            pdf.save('MyBill.pdf');
        }


        $scope._printInvoice = function () {
            $('#invoiceDetailSliderBody').css({ 'height': 'auto', 'overflow': 'visible' });
            // console.log(112121);
            setTimeout(function () {
                window.print();

                $('#invoiceDetailSliderBody').css({ 'height': 'auto', 'overflow': 'scroll' });

            }, 100);
        };


        ///
        global.sliderResize();

        window.onhashchange = function (e) {
            $timeout(function () {
                if ($scope._licenseTypeNameList.length > 0) {
                    $('.ppn-float-notification-duebill').show();
                }
            }, 100);
        };

    }]);

})(angular.module('AdminCoachModuleSPA'));