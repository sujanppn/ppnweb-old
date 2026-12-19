(function (module) {

    module.controller('EventReportOfPlayerCtrl', ['$scope', 'API', '$location', '$timeout', '$compile', 'dialogService', 'localStorageService', 'SchedulerService','$timeout',
        function ($scope, API, $location, $timeout, $compile, dialogService, localStorageService, SchedulerService, $timeout) {

            window.document.title = "Payment History";

            var _orgId = 0;
            var fromDate = moment.utc().add("months", -6).format("MM/DD/YYYY");
            var toDate = moment.utc().format("MM/DD/YYYY");
            var myUserId = localStorageService.userId;


            $scope._organizationList = [];
            $scope._filter = {
                EventTitle: "",
                FromDate: fromDate,
                ToDate: toDate,
                UserId: myUserId,
                OrganizationId: '',
            };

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

            var getOrgList = function () {
                var url = "/Profile/PlayerOrganizationsGet";
                if (_isParent)
                    url = "/Profile/PlayerOrganizationsGet?UserId=" + _selectedChildUserId;
                API.get(url, { ShowLoader: true }).then(function (data) {
                    if (data && data['Data']) {
                        $scope._organizationList = data['Data'];
                        if (data.Data.length) {
                            $scope._filter.OrganizationId = $scope._organizationList[0].OrganizationId;
                            $scope.reloadpaymentEventGrid();
                        }
                    }
                });
            }; getOrgList();



            $timeout(function () {
                $scope.eventReportGridOptions = {
                    excel: {
                        fileName: "EventReport.xlsx",
                        allPages: true
                    },
                    dataSource: {
                        schema: {
                            data: function (data) {
                                return data["DailyEventPayment"];
                            },
                            total: function (data) {
                                return data["Pagination"] ? data["Pagination"].TotalRecords : 0;
                            }
                        },
                        transport: {
                            read: function (e) {

                                if (!$scope._filter.UserId) {
                                    e.success({ DailyEventPayment: [], Pagination: { TotalRecords: 0 } });
                                }
                                else {
                                    var filterOptions = {
                                        StartDate: $scope._filter.FromDate,
                                        EndDate: $scope._filter.ToDate,
                                        OrganizationId: $scope._filter.OrganizationId,
                                        PageNumber: e.data.page,
                                        PageSize: e.data.pageSize,
                                        ShowAll: 0,
                                        UserId: $scope._filter.UserId
                                    };


                                    if (filterOptions && filterOptions.OrganizationId && filterOptions.OrganizationId > 0) {
                                        if (_isParent)
                                            filterOptions.UserId = _selectedChildUserId;
                                        API.getWithParams('/report/EventPaymentReportByUser', filterOptions, { ShowLoader: true }).then(function (data) {
                                            e.success(data.Data);
                                        }, function (err) {
                                            e.success({ DailyEventPayment: [], Pagination: { TotalRecords: 0 } });
                                        });
                                    }else{
                                        e.success({ DailyEventPayment: [], Pagination: { TotalRecords: 0 } });
                                    }
                                }
                            }
                        },
                        serverPaging: true,
                        serverSorting: false
                    },
                    pageable: {
                        pageSize: 20,
                        pageSizes: [20, 50, 100],
                        refresh: true,
                        messages: {
                            itemsPerPage: ""
                        }
                    },
                    sortable: false,
                    rowTemplate: kendo.template($("#eventReportByUserGrid_RowTemplate").html()),
                    columns: [
                        //{ field: "PlayerName", title: "Name", width: "15%" },
                        { field: "EventTitle", title: "Payment For", width: "25%" },
                        { field: "OrganizationName", title: "Organization", width: "20%" },
                        //{ field: "EventFee", title: "Fee", width: "10%" },
                        //{ field: "DiscountAmount", title: "Discount", width: "10%" },
                        { field: "PaymentMethodDisplayName", title: "Payment Method", width: "10%" },
                        { field: "PaymentStatus", title: "Payment Status", width: "10%" },
                          //{ field: "", title: "Confirmation Number", width: "10%" },
                        { field: "TotalPaidAmt", title: "Total Amt", width: "10%" },
                        //{ field: "TransactionFee", title: "Tr. Fee" },
                        //{ field: "CreditCardFee", title: "Cr. Fee" },
                        //{ field: "RefundedAmount", title: "Refunded Amt" },
                        { field: "PaidDate", title: "Paid Date", width: "10%" }
                    ]
                };
            }, 500);






            $scope.reloadpaymentEventGrid = function () {
                $timeout(function () {
                    try {
                        var grid = $("#eventReportGrid").data("kendoGrid");
                        grid.dataSource.page(1);
                    }
                    catch (e) {
                        console.log(e);
                    }
                }, 1000);
            };

            var eventReportGrid;
            $scope.searchEventListByUser = function () {
                eventReportGrid = $("#eventReportGrid").data("kendoGrid");
                eventReportGrid.dataSource.page(1);
                eventReportGrid.dataSource.read();
            };

            var callbackOpenEventDetail = function () {
                global.slideModalShow('#PlayerReadOnlyTemplateSlider', '.page-header', 'M');
            }

            SchedulerService.commonServices($scope);

            $scope.showEventDetailSlider = function (eventMetaId) {
                SchedulerService.refreshEventDetail(eventMetaId, $scope, callbackOpenEventDetail);
            };
            $scope.PlayerReadOnlyTemplateSliderCloseBtn = function () {
                global.slideModalShow('#PlayerReadOnlyTemplateSlider', '.page-header', 'M');
            };
            $scope.PlayerReadOnlyTemplateSliderCompExp = function () {
                global.slideModalMinMax('#PlayerReadOnlyTemplateSlider', '.page-header');
            };

            global.sliderResize();

        }]);


})(angular.module('PlayerModuleSPA'));