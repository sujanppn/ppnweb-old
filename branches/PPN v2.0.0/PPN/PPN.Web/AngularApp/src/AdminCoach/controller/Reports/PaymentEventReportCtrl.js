(function (module) {

    module.controller('PaymentEventReportCtrl', ['$scope', 'API', '$location', '$timeout', '$compile', '$rootScope', '$window', '$filter', 'dialogService',
        function ($scope, API, $location, $timeout, $compile, $rootScope, $window, $filter, dialogService) {

            var setTitle = function () {

                if ($scope.$parent.isEventsPayment != 1 && $scope.$parent.isEventsPayment === undefined) {
                    $window.document.title = "Events & Payments";
                }

            }; setTitle();

            var _orgId = 0;
            $scope._org = {
                Name: "",
                Logo: baseURL + "/Content/images/dummy-org-img.jpg"
            };
            //$scope.defaultOrgLogo = baseURL + "/Content/images/dummy-org-img.jpg";

            $scope.eventLocation = '';

            if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                _orgId = localStorage['_OrgId'];
                var org = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles)['ROLELIST'], 'OrganizationId', _orgId, null);
                if (org !== null) {
                    $scope._org.Name = org.OrganizationName;
                    //org.OrganiztionLogo = org.OrganiztionLogo.replace("jpg","JPEG")
                    if (org.OrganiztionLogo) {
                        $scope._org.Logo = window.apiBaseURL + org.OrganiztionLogo;
                    }
                }
            }
            $scope.defaultUserImage = profileImg = baseURL + "/Content/assets/images/ppn/user.jpg";

            $scope.filterModel = {
                SearchText: '',
                StartDate: '',
                EndDate: ''
            };

            $scope.exportApiParms = {};
            $scope.CashChequeUpdateModel = {};

            $scope.listOfEventPlayers = [];
            $scope.listOfYear = [];

            var date = new Date();

            var currentYear = date.getFullYear();
            var currentMonth = date.getMonth() + 1;
            var createYears = function () {
                var startYear = 2016;
                for (var i = startYear; i <= (currentYear + 1); i++) {
                    $scope.listOfYear.push({
                        "Value": i,
                        "DisplayValue": i
                    });
                }
            }; createYears();

            $scope.month = '';
            $scope.year = '';
            $scope.month = currentMonth;
            $scope.year = currentYear;

            $scope.isSignedUp = false;
            $scope.isInterested = false;
            $scope.isWaitingList = false;
            $scope.eventMetaId = '';
            $scope.lstTitle = '';
            $scope.playerSrch = {};

            $scope.eventInfo = {};
            $scope.paymentEventFee = {};
            $scope.exportApiParams = {};

            $scope.totalAmountCollectedModel = {};

            $scope.dataList = [];

            //refund
            $scope.refund = {};

            $scope.setStartDateAndEndDate = function () {
                var lastDay = new Date(parseInt($scope.year), parseInt($scope.month), 0);
                $scope.filterModel.StartDate = $scope.month + '/' + 1 + '/' + $scope.year;
                $scope.filterModel.EndDate = moment(lastDay.toString()).format('MM/DD/YYYY');

                $scope.exportApiParams = {
                    OrganizationId: _orgId,
                    PageNumber: '',
                    PageSize: '',
                    Dir: '',
                    Field: '',
                    SearchText: '',
                    StartDate: $scope.filterModel.StartDate,
                    EndDate: $scope.filterModel.EndDate,
                    ShowAll: 1
                };
            };
            $scope.setStartDateAndEndDate();

            var getPaymentEventGridOptions = function () {

                $scope.paymentEventGridOptions = {
                    //toolbar: ["excel"],
                    //excel: {
                    //    fileName: "Events & Payments.xlsx",
                    //    allPages: true,
                    //  //  filterable: true
                    //},
                    dataSource: {
                        schema: {
                            data: function (data) {
                                return data["PaymentEventList"];
                            },
                            total: function (data) {
                                return data["Pagination"].TotalRecords;
                            }
                        },
                        transport: {
                            read: function (e) {
                                var dir = "asc";
                                var field = "EventTitle";
                                if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                    field = e.data.sort[0].field;
                                    dir = e.data.sort[0].dir;
                                }

                                var filterOptions = {
                                    OrganizationId: _orgId,
                                    PageNumber: e.data.page,
                                    PageSize: e.data.pageSize,
                                    Dir: dir,
                                    Field: field,
                                    SearchText: $scope.filterModel.SearchText,
                                    StartDate: $scope.filterModel.StartDate,
                                    EndDate: $scope.filterModel.EndDate,
                                    TimeZoneIdentifier: global.userTimezoneOffset
                                };

                                API.getWithParams('/report/PaymentEventGet', filterOptions, { ShowLoader: true }).then(function (data) {

                                    data = data.Data;
                                    if (data !== undefined && data !== null) {
                                        e.success(data);
                                        // $scope.dataList = data.PaymentEventList;
                                        $scope.totalAmountCollectedModel = data.TotalAmountCollectedModel;
                                    }
                                    else {

                                        e.success({ "Pagination": { TotalRecords: 0 }, "PaymentEventList": [] });
                                    }
                                }, function (err) {
                                    e.success({ "Pagination": { TotalRecords: 0 }, "PaymentEventList": [] });
                                });
                            }
                        },
                        pageSize: 20,
                        serverPaging: true,
                        serverSorting: true
                    },
                    pageable: {
                        pageSize: 20,
                        pageSizes: [20, 50, 100],
                        refresh: true,
                        messages: {
                            itemsPerPage: ""
                        }
                    },
                    rowTemplate: kendo.template($("#paymentReportGridOptionsRowTemplate").html()),
                    sortable: true,
                    groupable: false,
                    pageSize: 20,
                    columns: [
                        { field: "EventTitle", title: "Events", width: 300 },
                        { field: "StartDate", title: "Date/Time", width: 180 },
                        { field: "Location", title: "Location", width: 220 },
                        { field: "SignedUp", title: "Attendee Count", width: 80 },
                        //{ field: "Interested", title: "Interested", width: "4%" },
                        //{ field: "InWaitingList", title: "Waiting", width: "4%" },

                        //{ field: "ScheduledBy", title: "Scheduled By", width: 100 },
                        { field: "FeeAmount", title: "Event Fee", width: 70 },
                        { field: "NetPPNToOrgAmount", title: "Amount", width: 80 }
                    ]

                };
            };

            var getReportData = function () {
                getPaymentEventGridOptions();
            };
            getReportData();

            $scope.reloadpaymentEventGrid = function () {
                // try { $scope.paymentEventGridName.dataSource.read(); } catch (ex) { };

                var grid = $("#paymentEventGridId").data("kendoGrid");
                grid.dataSource.page(1);
            };

            $scope.getEventPlayerList = function () {
                var filterOptions = {};
                filterOptions = {
                    EventMetaId: $scope.eventMetaId,
                    PageNumber: '',
                    PageSize: '',
                    Dir: '',
                    Field: '',
                    IsWaitingList: $scope.isWaitingList,
                    IsInterested: $scope.isInterested,
                    IsSignedUp: $scope.isSignedUp,
                    // SearchText: $scope.playerSrch.PlayerName,
                    ShowAll: true,
                    TimeZoneIdentifier: global.userTimezoneOffset
                };

                API.getWithParams('/report/PaymentEventPlayerListGet', filterOptions, { ShowLoader: true }).then(function (data) {
                    $scope.listOfEventPlayers = [];

                    if (data.Data && data.Data.PaymentEventPlayerList.length > 0) {
                        $scope.listOfEventPlayers = data.Data.PaymentEventPlayerList;
                    }
                    $scope.paymentEventFee = data.Data.PaymentEventFee;

                }, function (err) {
                    console.log(err);
                });

            };

            var refreshPlayerListGird = function () {
                var grid = $("#paymentEventPlayerLstGridNameId").data("kendoGrid");
                var dataSource = grid.dataSource;
                var options = grid.options;
                options.columns = $scope.isSignedUp ? gridColArrayPayment : gridColArrayPayment;
                grid.destroy();
                $("#paymentEventPlayerLstGridNameId").empty().kendoGrid(options);
            };

            $scope.reloadPlayerGrid = function () {
                $("#paymentEventPlayerLstGridNameId").data("kendoGrid").dataSource.read();
            };

            $scope.getPlayerList = function (eventInfo, option) {

                var startDate = moment(eventInfo.StartDateWithTimeZone.toString()).format('MM/DD/YYYY');
                var endDate = moment(eventInfo.EndDateWithTimeZone.toString()).format('MM/DD/YYYY');

                if (startDate == endDate) {
                    var sTime = moment.utc(eventInfo.StartDateWithTimeZone.toString()).format('h:mm:a');
                    var eTime = moment.utc(eventInfo.EndDateWithTimeZone.toString()).format('h:mm:a');
                    eventInfo.StartDateWithTimeZone = startDate.toString() + '(' + sTime + ' - ' + eTime + ')';
                } else {
                    eventInfo.StartDateWithTimeZone = moment.utc(eventInfo.StartDateWithTimeZone.toString()).format('MM/DD/YYYY h:mm:a'); // + ' - ' + moment.utc(eventInfo.EndDateWithTimeZone.toString()).format('MM/DD/YYYY h:mm:a');
                }

                $scope.playerSrch = {};
                if (option == 'Interested') {
                    $scope.isInterested = true;
                    $scope.lstTitle = 'Interested Player List';
                }
                else {
                    $scope.isInterested = false;
                }
                if (option == 'SignedUp') {
                    $scope.isSignedUp = true;
                    $scope.lstTitle = 'Attendee Players';

                } else {
                    $scope.isSignedUp = false;
                }
                if (option == 'Waiting') {
                    $scope.isWaitingList = true;
                    $scope.lstTitle = 'Waiting Up Player List';
                } else {
                    $scope.isWaitingList = false;
                }
                $scope.eventMetaId = eventInfo.EventMetaId;
                $scope.eventInfo = eventInfo;

                try {

                    $scope.getEventPlayerList();
                    global.slideModalShow('#PaymentEventPlayerListSlider', '.page-header', 'F');
                } catch (ex) {
                    console.log(ex);
                }
            };

            $scope.PaymentEventPlayerListSliderCloseBtn = function () {
                global.slideModalShow('#PaymentEventPlayerListSlider', '.page-header', 'F');
                $('#PaymentEventPlayerListSlider.popupSlide').removeAttr('size');
                $.each($('.payment-parent-div').find($('.yesPrint.noPrint')), function (k, v) {
                    $(this).removeClass('noPrint');
                });
            };

            $scope.PaymentEventPlayerListSliderCompExp = function () {
                global.slideModalMinMax('#PaymentEventPlayerListSlider', '.page-header', 'F');
            };

            function printGrid() {

                var TotalText = $('#totalShowId').text();

                var gridElement = $('#paymentEventGridId'),
                    printableContent = '',
                    win = window.open('', '', 'width=900, height=700, resizable=1, scrollbars=1'),
                    doc = win.document.open();

                var htmlStart =
                    '<!DOCTYPE html>' +
                    '<html>' +
                    '<head>' +
                    '<meta charset="utf-8" />' +
                    '<title>Events & Payments</title>' +
                    '<link href="https://kendo.cdn.telerik.com/' + kendo.version + '/styles/kendo.common.min.css" rel="stylesheet" /> ' +
                    '<style>' +
                    'html { font: 11pt sans-serif; }' +
                    '.k-grid { border-top-width: 0; }' +
                    '.k-grid, .k-grid-content { height: auto !important; }' +
                    '.k-grid-content { overflow: visible !important; }' +
                    'div.k-grid table { table-layout: auto; width: 100% !important; }' +
                    '.k-grid .k-grid-header th { border-top: 1px solid; }' +
                    '.k-grouping-header, .k-grid-toolbar, .k-grid-pager > .k-link { display: none; }' +
                    '.k-grid-pager { display: none; }' + // optional: hide the whole pager
                    '</style>' +
                    '</head>' +
                    '<body>' +
                    '<center><h3>Events & Payments</h3></center>';

                var htmlEnd =
                    '<div style="float:right;"><b>' + TotalText + '</b></div>' +
                    '</body>' +
                    '</html>';

                var gridHeader = gridElement.children('.k-grid-header');
                if (gridHeader[0]) {
                    var thead = gridHeader.find('thead').clone().addClass('k-grid-header');
                    printableContent = gridElement
                        .clone()
                        .children('.k-grid-header').remove()
                        .end()
                        .children('.k-grid-content')
                        .find('table')
                        .first()
                        .children('tbody').before(thead)
                        .end()
                        .end()
                        .end()
                        .end()[0].outerHTML;
                } else {
                    printableContent = gridElement.clone()[0].outerHTML;
                }

                doc.write(htmlStart + printableContent + htmlEnd);
                doc.close();

                setTimeout(function () {
                    win.print();
                }, 500);

            };

            $scope.printPaymentEventReport = function (divID) {
                printGrid();
            };

            $scope.printPaymentEventPlayerList = function () {

                $('#printButtonInPlayerListId').hide();

                var divToPrint = document.getElementById('paymentEventPlayerId');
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
                    "<html><head><title></title></head><body><center><h3>Attendee Players</h3></center><br>" +
                    htmlToPrint + "</body></html>";
                newWin.document.write(htmlToPrintFinal);
                newWin.print();
                newWin.close();

                $('#printButtonInPlayerListId').show();
            };

            $rootScope.callRootScope = function (item, year) {

                var lastDayOfMonth = new Date(parseInt(year), parseInt(item.MonthNumber), 0);
                $scope.month = item.MonthNumber;
                $scope.year = year,
                    $scope.filterModel.StartDate = item.MonthNumber + '/' + 1 + '/' + year;
                $scope.filterModel.EndDate = moment(lastDayOfMonth.toString()).format('MM/DD/YYYY');
                $scope.setStartDateAndEndDate();
                $scope.reloadpaymentEventGrid();

                $scope.$parent.PaymentEventSliderOpen();

                setTimeout(function () {
                    $('.append-this-section').appendTo(".append-here");
                }, 500);
            };

            $scope.openRefundSlider = function (item) {

                $scope.refund = {};
                $scope.refund.PlayerName = item.PlayerName;
                $scope.refund.Profileimage = item.Profileimage;
                $scope.refund.PaymentGUID = item.PaymentGUID;
                $scope.refund.MaxRefundAmount = item.MaxRefundAmount;

                var num = $filter('number')(item.MaxRefundAmount, 2);
                $scope.refund.Amount = num;
                global.slideModalShow('#PaymentEventPlayerRefundSlider', '.page-header', 'S');

            };

            $scope.openCashChequeUpdateSlider = function (item, fee) {

                $scope.CashChequeUpdateModel = {};

                $scope.CashChequeUpdateModel.PlayerName = item.PlayerName;
                $scope.CashChequeUpdateModel.Profileimage = item.Profileimage;
                $scope.CashChequeUpdateModel.PaymentGUID = item.PaymentGUID;

                $scope.CashChequeUpdateModel.EventMetaId = $scope.eventMetaId;
                $scope.CashChequeUpdateModel.UserId = item.UserId;
                try {
                    if (typeof fee === "string" && fee.indexOf("$") > -1) {
                        fee = $filter('number')(parseInt(fee.replace("$", "").trim()), 2);
                    }
                    else if (typeof fee === "number") {
                        fee = $filter('number')(parseInt(fee), 2);
                    }
                    $scope.CashChequeUpdateModel.ChequeAmount = fee;
                } catch (e) {
                    console.log(e);
                    $scope.CashChequeUpdateModel.ChequeAmount = 0;
                }

                global.slideModalShow('#CashChequeUpdateSlider', '.page-header', 'S');

            };


            $scope.saveCashChequeUpdate = function () {

                //alert(JSON.stringify($scope.CashChequeUpdateModel));

                var data = {
                    "EventPaymentId": 0,
                    "ChequeAmount": $scope.CashChequeUpdateModel.ChequeAmount,
                    "ChequeNumber": $scope.CashChequeUpdateModel.ChequeNumber,
                    "PaymentGUID": $scope.CashChequeUpdateModel.PaymentGUID
                };

                if (confirm('Are you sure?')) {
                    API.post('/Scheduler/EventPaymentUpdateCashChequeByCoach', data).then(function (data) {
                        $scope.getEventPlayerList();
                        $scope.CashChequeUpdateSliderCloseBtn();
                    });
                }

            };

            $scope.cancelEventCashPayment = function () {
                var data = {
                    PaymentGUID: $scope.CashChequeUpdateModel.PaymentGUID,
                    EventMetaId: $scope.CashChequeUpdateModel.EventMetaId,
                    RequestingUserId: localStorage['_UserId']
                };

                dialogService.showDialog("Confirmation", "Do you want to cancel this user's payment?")
                    .then(function (res) {
                        API.post('/Scheduler/EventCashPaymentCancel', data).then(function (data) {
                            $scope.getEventPlayerList();
                            $scope.CashChequeUpdateSliderCloseBtn();
                        });
                    });

            };

            $scope.saveRefundAmount = function () {

                var data = {
                    "EventPaymentId": 0,
                    "Refund": $scope.refund.Amount,
                    "PaymentGUID": $scope.refund.PaymentGUID
                };

                if (confirm('Are you sure want to refund $' + $scope.refund.Amount + ' amount?')) {
                    API.post('/Scheduler/EventPaymentRefund', data).then(function (data) {
                        $scope.getEventPlayerList();
                        $scope.PaymentEventPlayerRefundSliderCloseBtn();
                    });
                }
            };

            $scope.CashChequeUpdateSliderCloseBtn = function () {
                global.slideModalShow('#CashChequeUpdateSlider', '.page-header', 'S');

            };

            $scope.CashChequeUpdateSliderCompExp = function () {

                global.slideModalMinMax('#CashChequeUpdateSlider', '.page-header');
            };


            $scope.PaymentEventPlayerRefundSliderCloseBtn = function () {
                global.slideModalShow('#PaymentEventPlayerRefundSlider', '.page-header', 'S');

            };

            $scope.PaymentEventPlayerRefundSliderCompExp = function () {

                global.slideModalMinMax('#PaymentEventPlayerRefundSlider', '.page-header');
            };

            $scope.showEventInfo = function (eventInfo) {
                $scope.$broadcast('callJoinEventDetailsCtrl', { EventMetaId: eventInfo.EventMetaId, EventTitle: eventInfo.EventTitle });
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
            global.sliderResize();

        }]);


})(angular.module('AdminCoachModuleSPA'));