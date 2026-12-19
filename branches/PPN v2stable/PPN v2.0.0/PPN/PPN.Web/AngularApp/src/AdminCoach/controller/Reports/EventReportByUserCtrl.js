(function (module) {

    module.controller('EventReportByUserCtrl', ['$scope', 'API', '$location', '$timeout', '$compile', 'dialogService', 'localStorageService', 'SchedulerService',
        function ($scope, API, $location, $timeout, $compile, dialogService, localStorageService, SchedulerService) {

            window.document.title = "Event Report";

            var _orgId = localStorageService.getOrgId();
            var fromDate = moment.utc().add("months", -6).format("MM/DD/YYYY");
            var toDate = moment.utc().format("MM/DD/YYYY");

            $scope._filter = {
                EventTitle: "",
                FromDate: fromDate,
                ToDate: toDate,
                UserId: 0,
                PlayerName: ""
            };
                       
            $scope.userList_kOptions = {
                filter: "contains",
                //valuePrimitive: true,
                dataSource: {
                    serverFiltering: true,
                    transport: {
                        read: function (e) {
                            var searchText = "";
                            if (e.data.filter && e.data.filter.filters.length) {
                                searchText = e.data.filter.filters[0].value;
                            }

                            var filterOptions = {
                                OrgId: _orgId,
                                PageNumber: 1,
                                PageSize: 20,
                                Dir: "asc",
                                Field: "PlayerName",
                                UserStatuses: "activeUserstatus,inactiveUserstatus",
                                PlayerName: searchText
                            };

                            API.getWithParams('/orgplayer/Get', filterOptions, { ShowLoader: true }).then(function (data) {
                                data = data.Data;
                                e.success(data.Players);
                            }, function (err) {
                                e.success([]);
                            });
                        }
                    }
                },
                dataTextField: "PlayerName",
                dataValueField: "UserId",
                optionLabel: "Select a player.."
            };

            var getPaymentEventGridOptions = function () {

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
                                    //var dir = "asc";
                                    //var field = "EventTitle";
                                    //if (e.data.sort && e.data.sort[0]) {
                                    //    field = e.data.sort[0].field;
                                    //    dir = e.data.sort[0].dir;
                                    //}
                                    var filterOptions = {
                                        StartDate: $scope._filter.FromDate,
                                        EndDate: $scope._filter.ToDate,
                                        OrganizationId: _orgId,
                                        PageNumber: e.data.page,
                                        PageSize: e.data.pageSize,
                                        ShowAll: 0,
                                        UserId: $scope._filter.UserId
                                    };

                                    API.getWithParams('/report/EventPaymentReportByUser', filterOptions, { ShowLoader: true }).then(function (data) {
                                        e.success(data.Data);
                                    }, function (err) {
                                        e.success({ DailyEventPayment: [], Pagination: { TotalRecords: 0 } });
                                    });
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
                        { field: "EventTitle", title: "Event", width: "20%" },
                        { field: "SeasonName", title: "Season", width: "15%" },
                        //{ field: "EventFee", title: "Fee", width: "10%" },
                        //{ field: "DiscountAmount", title: "Discount", width: "10%" },
                        { field: "PaymentMethodDisplayName", title: "Payment Method", width: "10%" },
                        { field: "PaymentStatus", title: "Payment Status", width: "10%" },
                        { field: "TotalPaidAmt", title: "Total Amt", width: "10%" },
                        //{ field: "TransactionFee", title: "Tr. Fee" },
                        //{ field: "CreditCardFee", title: "Cr. Fee" },
                        //{ field: "RefundedAmount", title: "Refunded Amt" },
                        { field: "PaidDate", title: "Paid Date", width: "10%" }
                    ]
                };
            };

            getPaymentEventGridOptions();
                        
            $scope.searchEventListByUser = function () {
                $("#eventReportGrid").data("kendoGrid").dataSource.read();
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


})(angular.module('AdminCoachModuleSPA'));