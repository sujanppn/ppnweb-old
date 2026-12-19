(function (module) {

    module.controller('PaymentAndBalanceCtrl', ['$http', '$scope', 'API', '$location', '$timeout', '$compile', '$window', 'blockUI', '$filter', 'dialogService',
        function ($http, $scope, API, $location, $timeout, $compile, $window, blockUI, $filter, dialogService) {

            $scope._dateToday = moment().format("MMMMYYYY");
            $scope.isExportClick = true;
            $scope.LastBalance = 0;
            $scope.isEventsPayment = 0;
            var setTitle = function () {
                $scope.isEventsPayment = 1;
                $window.document.title = "Payments & Balance";
            }; setTitle();

            var _orgId = 0;

            if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                _orgId = localStorage['_OrgId'];
            }
            $scope.listOfYear = [];
            $scope.year = '';

            $scope.selectedYear = '';

            $scope.listOfPaymentAndBalance = [];
            $scope.orgPaymentDetailReportList = [];

            $scope.searchModel = {
                StartDate: '',
                EndDate: '',
                OrganizationId: _orgId
            };
            $scope.defaultUserImage = profileImg = baseURL + "/Content/assets/images/ppn/user.jpg";
            var date = new Date();
            var currentYear = date.getFullYear();
            $scope.year = currentYear;

            $scope._currentDate = new Date();

            var createYears = function () {
                var startYear = 2016;
                for (var i = startYear; i <= (currentYear + 1) ; i++) {
                    $scope.listOfYear.push({
                        "Value": i,
                        "DisplayValue": i
                    });
                }
            };
            createYears();

            $scope.getPaymentAndBalanceReport = function () {

                API.getWithParams('/report/OrgPaymentReport', $scope.searchModel, { ShowLoader: true }).then(function (data) {

                    $scope.LastBalance = data.Data.LastBalance;
                    $scope.listOfPaymentAndBalance = data.Data.Reports;
                    $scope.selectedYear = $scope.year;

                }, function (err) {

                });

            };
            //$scope.getPaymentAndBalanceReport();

            $scope.setSearchModel = function () {
                $scope.searchModel.StartDate = '1/1/' + $scope.year;
                $scope.searchModel.EndDate = '12/31/' + $scope.year; //moment(yearLastDay.toString()).format('MM/DD/YYYY');
                $scope.getPaymentAndBalanceReport();
            };
            $scope.setSearchModel();

            $scope.PaymentEventSliderOpen = function () {
                global.slideModalShow('#PaymentEventSlider', '.page-header', 'F');
            };

            $scope.PaymentEventSliderCloseBtn = function () {
                global.slideModalShow('#PaymentEventSlider', '.page-header', 'F');
                $('#PaymentEventSlider.popupSlide').removeAttr('size');
            };

            $scope.PaymentEventSliderCompExp = function () {
                global.slideModalMinMax('#PaymentEventSlider', '.page-header', 'F');
            };

            $scope.getReceivedFromPPNDetail = function (item, year) {

                var monthLastDay = new Date(parseInt(year), parseInt(item.MonthNumber), 0);
                //var startDate = 1 + '/' + item.MonthNumber + '/' + year;
                var startDate = item.MonthNumber + '/1/' + year;
                var endDate = moment(monthLastDay.toString()).format('MM/DD/YYYY');

                $scope.filterOptions = {
                    OrganizationId: _orgId,
                    StartDate: startDate,
                    EndDate: endDate
                };

                API.getWithParams('/report/OrgPaymentDetailReport', $scope.filterOptions, true).then(function (data) {
                    if (data.Data) {
                        $scope.orgPaymentDetailReportList = data.Data;
                    }
                });
                global.slideModalShow('#receivedFromPPNDetailSlider', '.page-header', 'F');
            };


            $scope.receivedFromPPNDetailSliderCloseBtn = function () {

                global.slideModalShow('#receivedFromPPNDetailSlider', '.page-header', 'F');
                $('#receivedFromPPNDetailSlider.popupSlide').removeAttr('size');
            };

            $scope.receivedFromPPNDetailSliderCompExp = function () {
                global.slideModalMinMax('#receivedFromPPNDetailSlider', '.page-header', 'F');
            };

            $scope.printPaymentAndBalance = function () {
                $timeout(function () {
                    window.print();
                }, 500);
            };

            var downloadBlockUI = blockUI.instances.get('downloadBlockUI');

            $scope.ImageUrl = function (orgPaymentId, docId, filename) {

                downloadBlockUI.start('downloading....');
                $http({
                    method: 'GET',
                    cache: false,
                    url: apiURL + "/report/DownloadOrgPaymentReportFile?OrgPaymentId=" + orgPaymentId + '&ReferenceFileCode=' + docId,
                    responseType: 'arraybuffer',
                    headers: {
                        'Content-Type': 'application/json; charset=utf-8'
                    }

                }).success(function (data, status) {
                    var contentType = 'application/octet-stream';
                    var success = false;


                    try {

                        if (typeof Blob !== "function") {
                            console.log("Bob !function");
                        }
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
                                    //link.rel = 'stylesheet';
                                    link.href = url;// window.URL.createObjectURL(blob);
                                    //document.body.appendChild(link);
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
                        //safari.self.tab.dispatchMessage("open_new_tab", url);
                    }


                }).error(function (data, status) {
                    console.log("Request failed with status: " + status);
                    downloadBlockUI.stop();
                });
            }


            $scope.getFile = function (item) {

                var fileName = item.ReferenceFile;
                var code = item.ReferenceFileCode;
                $scope.ImageUrl(item.OrgPaymentId, code, fileName);

            };

            $scope.printReceivedFromPPNDetailSlider = function (divID) {

                ////Get the HTML of div
                //var divElements = document.getElementById(divID).innerHTML;
                ////Get the HTML of whole page
                //var oldPage = document.body.innerHTML;

                ////Reset the page's HTML with div's HTML only
                //document.body.innerHTML =
                //  "<html><head><title></title></head><body><br><br><br>" +
                //  divElements + "</body>";

                ////Print Page
                //window.print();

                ////Restore orignal HTML
                //document.body.innerHTML = oldPage;

                $.each($('.paymentAndBalance-parent-div').find($('.yesPrint')), function (k, v) {
                    $(this).addClass('noPrint');
                });
                $timeout(function () {
                    window.print();
                }, 1000);

            };

            $scope.paymentSource = {
                PaymentSourceList: [],
                CashChequePaymentList: [],
                PendingPaymentDetailList: [],
                DailyMembershipPaymentDetailList: [],
                BalanceDue: ''
            };
            $scope.cashChequeUpdateModel = {};

            $scope.CurrentItemGetModel = {};
            $scope.isOpenPaymentRpt = false;

            $scope.getPaymentSource = function (item, year, balance) {
                $scope.CurrentItemGetModel = {};
                $scope.CurrentItemGetModel = item;
                var getPaymentSourceMdl = {};

                var lastDayOfMonth = new Date(parseInt(year), parseInt(item.MonthNumber), 0);

                getPaymentSourceMdl.StartDate = item.MonthNumber + '/' + 1 + '/' + year;
                getPaymentSourceMdl.EndDate = moment(lastDayOfMonth.toString()).format('MM/DD/YYYY');
                getPaymentSourceMdl.OrganizationId = _orgId;
                getPaymentSourceMdl.ShowAll = 1;

                API.getWithParams('/report/DailyEventPaymentDetail', getPaymentSourceMdl, { ShowLoader: true }).then(function (data) {

                    $scope.paymentSource.PaymentSourceList = data.Data['DailyEventPayment'];
                    $scope.paymentSource.BalanceDue = balance;
                    $scope.paymentSource.SettledAmount = item.SettledAmount;
                    $scope.paymentSource.CollectedByPPN = item.CollectedByPPN;
                    $scope.paymentSource.YearNumber = item.YearNumber;
                    $scope.paymentSource.MonthName = item.MonthName;
                    $scope.paymentSource.OrgMembershipCollection = parseFloat(item.OrgMembershipCollection);
                    $scope.paymentSource.EventPaymentCollection = parseFloat(item.EventPaymentCollection);
                    $scope.paymentSource.ReservationCollection = parseFloat(item.ReservationCollection);

                    try {
                        item.Balance = item.Balance ? parseFloat(item.Balance) : 0;
                        item.ReceivedFromPPN = item.ReceivedFromPPN ? parseFloat(item.ReceivedFromPPN) : 0;
                        item.CollectedByPPN = item.CollectedByPPN ? parseFloat(item.CollectedByPPN) : 0;
                        $scope.paymentSource.PastNetBalance = item.Balance + item.ReceivedFromPPN - item.CollectedByPPN;

                    } catch (e) {
                        $scope.paymentSource.PastNetBalance = 0;
                    }

                    if (!$scope.isOpenPaymentRpt) {
                        global.slideModalShow('#paymentSourceSlider', '.page-header', 'F');
                    }

                    //  $scope.getCashChequePaymentSource(item, year);

                }, function (err) {
                    console.log(err);
                });

                $scope.getPendingPaymentSource(item, year);
                $scope.getdailyMembershipPaymentDetail(item, year);
                //Reservation Payment Report
                $scope.getReservationPaymentReportByDate(item, year);
            };
            
            $scope.getdailyMembershipPaymentDetail = function (item, year) {
                var lastDayOfMonth = new Date(parseInt(year), parseInt(item.MonthNumber), 0);
                var model = {};
                model.StartDate = item.MonthNumber + '/' + 1 + '/' + year;
                model.EndDate = moment(lastDayOfMonth.toString()).format('MM/DD/YYYY');
                model.OrganizationId = _orgId;
                model.ShowAll = 1;
                $scope.paymentSource.DailyMembershipPaymentDetailList = [];
                API.getWithParams('/report/DailyMembershipPaymentDetail', model, { ShowLoader: true }).then(function (data) {
                    $scope.paymentSource.DailyMembershipPaymentDetailList = data.Data['DailyMembershipPayment'];
                    $scope.paymentSource.OrgMembershipCollection = parseFloat(item.OrgMembershipCollection);
                    $scope.paymentSource.EventPaymentCollection = parseFloat(item.EventPaymentCollection);
                }, function (err) {
                    console.log(err);
                });
            };

            //Reservation Payment Report
            $scope._reservationPaymentReportList = [];
            $scope.getReservationPaymentReportByDate = function (item, year) {
                var lastDayOfMonth = new Date(parseInt(year), parseInt(item.MonthNumber), 0);
                var model = {
                    StartDate: item.MonthNumber + '/' + 1 + '/' + year,
                    EndDate: moment(lastDayOfMonth.toString()).format('MM/DD/YYYY'),
                    OrganizationId: _orgId,
                    IsSettled: null
                };
                $scope.paymentSource.DailyMembershipPaymentDetailList = [];
                API.getWithParams('/reservation/GetReservationPaymentReport', model, { ShowLoader: true }).then(function (data) {
                    $scope._reservationPaymentReportList = data.Data;
                }, function (err) {
                    console.log(err);
                });
            };


            $scope.getCashChequePaymentSource = function (item, year) {

                var getCashChequePaymentSourceMdl = {};

                var lastDayOfMonth = new Date(parseInt(year), parseInt(item.MonthNumber), 0);

                getCashChequePaymentSourceMdl.StartDate = item.MonthNumber + '/' + 1 + '/' + year;
                getCashChequePaymentSourceMdl.EndDate = moment(lastDayOfMonth.toString()).format('MM/DD/YYYY');
                getCashChequePaymentSourceMdl.OrganizationId = _orgId;
                getCashChequePaymentSourceMdl.ShowAll = 1;

                API.getWithParams('/report/DailyEventPaymentCashCheckDetail', getCashChequePaymentSourceMdl, { ShowLoader: true }).then(function (data) {
                    $scope.paymentSource.CashChequePaymentList = data.Data['EventPaymentCashCheck'];
                    $scope.paymentSource.BalanceDue = balance;
                    $scope.paymentSource.SettledAmountMemberShip = item.SettledAmount;
                    $scope.paymentSource.CollectedByPPNMemberShip = item.CollectedByPPN;
                    $scope.paymentSource.YearNumber = item.YearNumber;
                    $scope.paymentSource.MonthName = item.MonthName;
                    //try {
                    //    item.Balance = item.Balance ? parseFloat(item.Balance) : 0;
                    //    item.ReceivedFromPPN = item.ReceivedFromPPN ? parseFloat(item.ReceivedFromPPN) : 0;
                    //    item.CollectedByPPN = item.CollectedByPPN ? parseFloat(item.CollectedByPPN) : 0;
                    //    $scope.paymentSource.PastNetBalance = item.Balance + item.ReceivedFromPPN - item.CollectedByPPN;

                    //} catch (e) {
                    //    $scope.paymentSource.PastNetBalance = 0;
                    //}
                }, function (err) {
                    console.log(err);
                });

            };


            $scope.paymentSourceSliderCloseBtn = function () {
                $scope.isOpenPaymentRpt = false;
                global.slideModalShow('#paymentSourceSlider', '.page-header', 'F');
                $('#paymentSourceSlider.popupSlide').removeAttr('size');
            };

            $scope.creditCardPaymentsListPrint = function () {

                $('#CreditCardPaymentsListId').hide();
                $('.noPrint').hide();

                var divToPrint = document.getElementById('CreditCardPaymentPrintId');
                var htmlToPrint = '' +
                   '<style type="text/css">' +
                    'table.eventPaymentPlayerListCss,table.eventPaymentPlayerListCss th,td {' +
                    '' +
                    'border-collapse: collapse;' +
                    'padding: 10px;' +
                    'border: 1px solid black;' +
                    +
                    '}' +
                    'table{' +
                    'width: 100%;' +
                    '}' +
                    'th, td{' +
                    'padding: 10px;' +
                    '}' +
                    '.nTitle{' +
                    'font-size:25px;' +
                    '}' +
                    'table.sm-table,table.sm-table td{' +
                     'border:none;' +
                    '}' +
                    '</style>';
                htmlToPrint += divToPrint.outerHTML;
                newWin = window.open("");

                var htmlToPrintFinal =
                       "<html><head><title></title></head><body><center><h3></h3></center><br>" +
                       htmlToPrint + "</body></html>";
                newWin.document.write(htmlToPrintFinal);
                newWin.print();
                newWin.close();

                $('#CreditCardPaymentsListId').show();
                $('.noPrint').show();
            };

            $scope.cashCheckPaymentListPrint = function () {

                $('#CashCheckPaymentListId').hide();

                var divToPrint = document.getElementById('CashCheckPaymentPrintId');
                var htmlToPrint = '' +
                   '<style type="text/css">' +
                    'table.eventPaymentPlayerListCss,table.eventPaymentPlayerListCss th,td {' +
                    '' +
                    'border-collapse: collapse;' +
                    'padding: 10px;' +
                    'border: 1px solid black;' +
                    +
                    '}' +
                    'table{' +
                    'width: 100%;' +
                    '}' +
                    'th, td{' +
                    'padding: 10px;' +
                    '}' +
                    '.nTitle{' +
                    'font-size:25px;' +
                    '}' +
                    'table.sm-table,table.sm-table td{' +
                     'border:none;' +
                    '}' +
                    '</style>';
                htmlToPrint += divToPrint.outerHTML;
                newWin = window.open("");

                var htmlToPrintFinal =
                       "<html><head><title></title></head><body><center><h3>Payments</h3></center><br>" +
                       htmlToPrint + "</body></html>";
                newWin.document.write(htmlToPrintFinal);
                newWin.print();
                newWin.close();

                $('#CashCheckPaymentListId').show();
            };

            $scope.getPendingPaymentSource = function (item, year) {

                var getPendingPaymentModel = {};

                var lastDayOfMonth = new Date(parseInt(year), parseInt(item.MonthNumber), 0);

                getPendingPaymentModel.StartDate = item.MonthNumber + '/' + 1 + '/' + year;
                getPendingPaymentModel.EndDate = moment(lastDayOfMonth.toString()).format('MM/DD/YYYY');
                getPendingPaymentModel.OrganizationId = _orgId;
                getPendingPaymentModel.ShowAll = 1;

                API.getWithParams('/report/PendingEventPaymentDetail', getPendingPaymentModel, { ShowLoader: true }).then(function (data) {

                    $scope.paymentSource.PendingPaymentDetailList = data.Data['PendingEventPayment'];

                }, function (err) {
                    console.log(err);
                });

            };

            //Cash Cheque Update Slider 

            $scope.openCashChequeUpdateSlider = function (item, fee) {
                $scope.cashChequeUpdateModel = {};
                $scope._eventFee = fee;
                //$scope.cashChequeUpdateModel.PlayerName = item.PlayerName;
                //$scope.cashChequeUpdateModel.Profileimage = item.Profileimage;
                //$scope.cashChequeUpdateModel.PaymentGUID = item.PaymentGUID;

                $scope.cashChequeUpdateModel = item;

                if ($scope.cashChequeUpdateModel && $scope.cashChequeUpdateModel.ProfileImage) {
                    $scope.cashChequeUpdateModel.ProfileImage = apiBaseURL + $scope.cashChequeUpdateModel.ProfileImage;
                }

                try {
                    if (typeof fee === "string" && fee.indexOf("$") > -1) {
                        fee = $filter('number')(parseInt(fee.replace("$", "").trim()), 2);
                    }
                    else if (typeof fee === "number") {
                        fee = $filter('number')(parseInt(fee), 2);
                    }
                    $scope.cashChequeUpdateModel.ChequeAmount = fee;
                } catch (e) {
                    console.log(e);
                    $scope.cashChequeUpdateModel.ChequeAmount = 0;
                }

                global.slideModalShow('#CashChequeUpdateSlider', '.page-header', 'S');
            };



            $scope.openCashChequeMemberShipUpdateSlider = function (item,fee) {
                $scope.cashChequeMembershipUpdateModel = {};
                //$scope.cashChequeUpdateModel.PlayerName = item.PlayerName;
                //$scope.cashChequeUpdateModel.Profileimage = item.Profileimage;
                //$scope.cashChequeUpdateModel.PaymentGUID = item.PaymentGUID;

                $scope.cashChequeMembershipUpdateModel = item;

                if ($scope.cashChequeMembershipUpdateModel && $scope.cashChequeMembershipUpdateModel.ProfileImage) {
                    $scope.cashChequeMembershipUpdateModel.ProfileImage = apiBaseURL + $scope.cashChequeMembershipUpdateModel.ProfileImage;
                }

                try {
                    if (typeof fee === "string" && fee.indexOf("$") > -1) {
                        fee = $filter('number')(parseInt(fee.replace("$", "").trim()), 2);
                    }
                    else if (typeof fee === "number") {
                        fee = $filter('number')(parseInt(fee), 2);
                    }
                    $scope.cashChequeMembershipUpdateModel.ChequeAmount = fee;
                } catch (e) {
                    console.log(e);
                    $scope.cashChequeMembershipUpdateModel.ChequeAmount = 0;
                }

                global.slideModalShow('#CashChequeMemberShipUpdateSlider', '.page-header', 'S');
            };

            $scope.saveCashChequeUpdate = function () {
                if ($scope.cashChequeUpdateModel.ChequeAmount > $scope.EventFee)
                {
                    return;
                }
                var data = {
                    "EventPaymentId": 0,
                    "ChequeAmount": $scope.cashChequeUpdateModel.ChequeAmount,
                    "ChequeNumber": $scope.cashChequeUpdateModel.ChequeNumber,
                    "PaymentGUID": $scope.cashChequeUpdateModel.PaymentGUID
                };

                if (confirm('Are you sure?')) {
                    API.post('/Scheduler/EventPaymentUpdateCashChequeByCoach', data).then(function (data) {

                        $scope.getPendingPaymentSource($scope.CurrentItemGetModel, $scope.year);
                        $scope.isOpenPaymentRpt = true;
                        $scope.getPaymentSource($scope.CurrentItemGetModel, $scope.year);
                        $scope.CashChequeUpdateSliderCloseBtn();
                    });
                }

            };

            $scope.saveCashChequeMembershipUpdate = function () {

                var data = {
                    "ChequeAmount": $scope.cashChequeMembershipUpdateModel.ChequeAmount,
                    "ChequeNumber": $scope.cashChequeMembershipUpdateModel.ChequeNumber,
                    "PaymentGUID": $scope.cashChequeMembershipUpdateModel.PaymentGUID
                };

                if (confirm('Are you sure?')) {
                    API.post('/Scheduler/MembershipPaymentUpdateCashChequeByCoach', data).then(function (data) {

                        $scope.getdailyMembershipPaymentDetail($scope.CurrentItemGetModel, $scope.year);
                        $scope.isOpenPaymentRpt = true;
                       // $scope.getPaymentSource($scope.CurrentItemGetModel, $scope.year);
                        $scope.CashChequeMemberShipUpdateSliderCloseBtn();


                    });
                }

            };

            $scope.cancelEventCashPayment = function () {
                var data = {
                    PaymentGUID: $scope.cashChequeUpdateModel.PaymentGUID,
                    EventMetaId: $scope.cashChequeUpdateModel.EventMetaId,
                    RequestingUserId: localStorage['_UserId']
                };

                dialogService.showDialog("Confirmation", "Do you want to cancel this user's payment?")
                .then(function (res) {
                    API.post('/Scheduler/EventCashPaymentCancel', data).then(function (data) {
                        $scope.getPendingPaymentSource($scope.CurrentItemGetModel, $scope.year);
                        $scope.isOpenPaymentRpt = true;
                        $scope.getPaymentSource($scope.CurrentItemGetModel, $scope.year);
                        $scope.CashChequeUpdateSliderCloseBtn();
                    });
                });

            };

            $scope.cancelMembershipCashPaymentMembership = function () {
                var data = {
                    PaymentGUID: $scope.cashChequeMembershipUpdateModel.PaymentGUID,
                    OrgMembershipPaymentId: $scope.cashChequeMembershipUpdateModel.OrgMembershipPaymentId,
                    RequestingUserId: localStorage['_UserId']
                };

                dialogService.showDialog("Confirmation", "Do you want to cancel this user's payment?")
                    .then(function (res) {
                        API.post('/Scheduler/MembershipCashPaymentCancel', data).then(function (data) {
                            //$scope.getPendingPaymentSource($scope.CurrentItemGetModel, $scope.year);
                            $scope.isOpenPaymentRpt = true;
                            $scope.getdailyMembershipPaymentDetail($scope.CurrentItemGetModel, $scope.year);
                            $scope.CashChequeMemberShipUpdateSliderCloseBtn();
                        });
                    });
            };

            $scope.CashChequeUpdateSliderCloseBtn = function () {
                global.slideModalShow('#CashChequeUpdateSlider', '.page-header', 'S');
            };

            $scope.CashChequeUpdateSliderCompExp = function () {

                global.slideModalMinMax('#CashChequeUpdateSlider', '.page-header');
            };

            

            $scope.CashChequeMemberShipUpdateSliderCompExp = function () {

                global.slideModalMinMax('#CashChequeMemberShipUpdateSlider', '.page-header');
            };

            $scope.CashChequeMemberShipUpdateSliderCloseBtn = function () {
                global.slideModalShow('#CashChequeMemberShipUpdateSlider', '.page-header', 'S');
            };



            $scope.PendingPaymentListPrint = function () {

                $('#PendingPaymentListId').hide();
                $('.noPrintEditBtnCls').hide();

                var divToPrint = document.getElementById('PendingPaymentDetailPrintId');
                var htmlToPrint = '' +
                   '<style type="text/css">' +
                    'table.eventPaymentPlayerListCss,table.eventPaymentPlayerListCss th,td {' +
                    '' +
                    'border-collapse: collapse;' +
                    'padding: 10px;' +
                    'border: 1px solid black;' +
                    +
                    '}' +
                    'table{' +
                    'width: 100%;' +
                    '}' +
                    'th, td{' +
                    'padding: 10px;' +
                    '}' +
                    '.nTitle{' +
                    'font-size:25px;' +
                    '}' +
                    'table.sm-table,table.sm-table td{' +
                     'border:none;' +
                    '}' +
                    '</style>';
                htmlToPrint += divToPrint.outerHTML;
                newWin = window.open("");

                var htmlToPrintFinal =
                       "<html><head><title></title></head><body><center><h3>Pending Payments</h3></center><br>" +
                       htmlToPrint + "</body></html>";
                newWin.document.write(htmlToPrintFinal);
                newWin.print();
                newWin.close();

                $('#PendingPaymentListId').show();
                $('.noPrintEditBtnCls').show();
            };

            //refund  section

            $scope.refund = {};

            $scope.openRefundSlider = function (item, refundFor) {
                // console.log(JSON.stringify(item));
                $scope.refund = {};
                $scope.refund.redundConditionAgreeFlag = false;

                $scope.refund.refundFor = refundFor;
                $scope.refund.PlayerName = item.PlayerName;
                $scope.refund.ProfileImage = item.ProfileImage;
                $scope.refund.PaymentGUID = item.PaymentGUID;
                $scope.refund.MaxRefundAmount = item.MaxRefundAmount;
                var num = $filter('number')(item.MaxRefundAmount, 2);
                $scope.refund.Amount = num;
                global.slideModalShow('#PaymentEventPlayerRefundSlider', '.page-header', 'S');
            };

            $scope.saveRefundAmount = function () {

                if ($scope.refund.refundFor === 'EventPayments') {

                    var data = {
                        "EventPaymentId": 0,
                        "Refund": $scope.refund.Amount,
                        "PaymentGUID": $scope.refund.PaymentGUID
                    };
                    if (confirm('Are you sure want to refund $' + $scope.refund.Amount + ' amount?')) {
                        API.post('/Scheduler/EventPaymentRefund', data).then(function (data) {
                            $scope.isOpenPaymentRpt = true;
                            $scope.getPaymentSource($scope.CurrentItemGetModel, $scope.year);
                            $scope.PaymentEventPlayerRefundSliderCloseBtn();
                        });
                    }
                }

                if ($scope.refund.refundFor == 'MemberShipPayments') {
                    var dataObj = {
                        "OrgMembershipPaymentId": 0,
                        "Refund": $scope.refund.Amount,
                        "PaymentGUID": $scope.refund.PaymentGUID
                    };
                    // console.log('MemberShipPayments');
                    if (confirm('Are you sure want to refund $' + $scope.refund.Amount + ' amount?')) {
                        API.post('/OrgMembership/OrgMembershipPaymentRefund', dataObj).then(function (data) {
                            $scope.isOpenPaymentRpt = true;
                            $scope.getdailyMembershipPaymentDetail($scope.CurrentItemGetModel, $scope.year);
                            $scope.PaymentEventPlayerRefundSliderCloseBtn();
                        });
                    }
                }

            };

            $scope.PaymentEventPlayerRefundSliderCloseBtn = function () {
                global.slideModalShow('#PaymentEventPlayerRefundSlider', '.page-header', 'S');
            };

            $scope.PaymentEventPlayerRefundSliderCompExp = function () {
                global.slideModalMinMax('#PaymentEventPlayerRefundSlider', '.page-header');
            };

            //Reservation Payment Refund
            $scope.rs_refund = {};

            $scope.openReservationRefundSlider = function (item) {
                if (!item) {
                    return;
                }

                $scope.rs_refund = {
                    ReservationPaymentGuid: item.PaymentGUID,
                    Amount: item.ReservationFee, //item.TotalAmount, //$filter('number')(item.TotalAmount, 2).replace(",", ""),
                    OrganizationId: _orgId,
                    UserFullName: item.PaidBy,
                    ReservationTitle: item.ReservationTitle
                };
                
                global.slideModalShow('#ReservationPaymentRefundSlider', '.page-header', 'S');
            };

            $scope.refundReservationPayment = function () {
                dialogService.showDialog("Refund Confirmation", "Are you sure you want to refund $" + $scope.rs_refund.Amount + " amount?")
                .then(function (res) {
                    var model = {
                        ReservationPaymentGuid: $scope.rs_refund.ReservationPaymentGuid,
                        Amount: $scope.rs_refund.Amount,
                        OrganizationId: $scope.rs_refund.OrganizationId
                    };

                    API.post('/Reservation/RefundReservation', model).then(function (data) {
                        $scope.isOpenPaymentRpt = true;
                        $scope.getPaymentSource($scope.CurrentItemGetModel, $scope.year);
                        $scope.ReservationPaymentRefundSliderCloseBtn();
                    });
                });
            };

            $scope.ReservationPaymentRefundSliderCloseBtn = function () {
                global.slideModalShow('#ReservationPaymentRefundSlider', '.page-header', 'S');
            };

            $scope.ReservationPaymentRefundSliderCompExp = function () {
                global.slideModalMinMax('#ReservationPaymentRefundSlider', '.page-header', 'S');
            };

            $scope.showEventDetailSlider = function (eventInfo) {

				$scope.$broadcast('callJoinEventDetailsCtrl', { EventMetaId: eventInfo.EventMetaId, EventTitle: eventInfo.EventTitle, UserId: eventInfo.UserId});
                global.slideModalShow('#EventInfoReadOnlySlider', '.page-header', 'M');
                setTimeout(function () {
                    //$('.append-from .event-info-partial-detail .profile-general-info').appendTo('#append-div');
                    $('.append-from .main-content').appendTo('#append-div');
                    $('.event-info-width-fix').css({ 'max-width': '100%' });

                }, 200);

            };

            $scope.EventInfoReadOnlySliderCloseBtn = function () {
                global.slideModalShow('#EventInfoReadOnlySlider', '.page-header', 'S');
            };
            $scope.EventInfoReadOnlySliderCompExp = function () {
                global.slideModalMinMax('#EventInfoReadOnlySlider', '.page-header');
            };
        }]);


})(angular.module('AdminCoachModuleSPA'));