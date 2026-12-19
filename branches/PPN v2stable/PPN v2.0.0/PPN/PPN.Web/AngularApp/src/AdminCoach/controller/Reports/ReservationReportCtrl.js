
(function (module) {
    module.controller('ReservationReportCtrl', ['$scope', 'API', '$compile', '$timeout', 'localStorageService', 'ReservationUtility', '$location',
        function ($scope, API, $compile, $timeout, localStorageService, ReservationUtility, $location) {

        window.document.title = 'Reservation Report';
        
        var _orgId = localStorageService.getOrgId();
        $scope._currentSport = localStorageService.getCurrentSport();
        $scope._myUserId = localStorageService.userId;

        $scope._filter = {
            StartDate: moment().format("MM/01/YYYY"),
            EndDate: moment().format("MM/" + moment().daysInMonth() + "/YYYY"),
            TypeId: "",
            LocationId: "",
            StationId: "", 
            Title: "",
            BookedBy: [],
            BookedByName: "",
            IsSettled: null,
            OrganizationId: _orgId
        };
        $scope._locationList = [];
        $scope._stationTypeList = [];
        $scope._stationList = [];
        $scope._bookerList = [];
        $scope._resReportSummary = {
            NoOfReservations: "",
            HoursUsed: "",
            Revenue: ""
        };
        var allStationList = [];
        var isPrintReport = false;
        $scope._rvReportList = [];
        
        if (window.location.href.indexOf('reservationReportPrint') > -1) {
            isPrintReport = true;
        }

        if (isPrintReport) {
            var routeData = $location.search();

            //$scope._filter = {
            //    StartDate: moment().format("MM/01/YYYY"),
            //    EndDate: moment().format("MM/" + moment().daysInMonth() + "/YYYY"),
            //    TypeId: "",
            //    LocationId: "",
            //    StationId: "",
            //    Title: "",
            //    BookedBy: [],
            //    BookedByName: "",
            //    IsSettled: null,
            //    OrganizationId: _orgId
            //};

            var params = {
                PageNumber: 1,
                PageSize: 100,
                Dir: "",
                Field: "",
                ShowAll: true,
                StartDate: routeData.sd || $scope._filter.StartDate,
                EndDate: routeData.ed || $scope._filter.EndDate,
                StationTypeId: "",
                LocationId: "",
                StationId: "",
                Title: "",
                BookedBy: "",
                IsSettled: null,
                OrganizationId: _orgId
            };
            
            API.getWithParams('/Reservation/GetReservationReportMain', params, { ShowErrorMessage: false }).then(function (data) {
                $scope._resReportSummary = data.Data["ReservationReportSummary"];
                $scope._rvReportList = data.Data["ReservationReportList"];
                
                if ($scope._resReportSummary && $scope._filter.LocationId) {
                    API.get("/Reservation/GetLocationHavingStations/" + _orgId + "/true").then(function (data) {
                        $scope._locationList = data.Data;
                        var location = global.getMatchedPropertyByProperty($scope._locationList, 'LocationId', $scope._filter.LocationId, null);
                        var tempHour = parseInt($scope._resReportSummary.Hours) * 100;
                        tempHour = tempHour / ReservationUtility.getTotalOpenHoursByDatetime($scope._filter.StartDate, $scope._filter.EndDate, location.OpeningHour, location.ClosingHour);
                        $scope._resReportSummary.HoursUsedPercentage = tempHour;
                    });
                }
                else {
                    $scope._resReportSummary.HoursUsedPercentage = 0;
                }

                setTimeout(function () {
                    window.print();
                }, 2000);
            });
        }
        else {
            var getLocationLookup = function () {
                API.get("/Reservation/GetLocationHavingStations/" + _orgId + "/true").then(function (data) {
                    $scope._locationList = data.Data;
                });
            }
            getLocationLookup();

            var getStationList = function (locationId, stationTypeId) {
                if (!locationId) {
                    $scope._stationTypeList = [];
                    $scope._stationList = [];
                    allStationList = [];
                    return false;
                }
                var params = {
                    OrganizationId: _orgId,
                    ShowAll: true,
                    IsActive: true,
                    LocationId: locationId || null
                }
                API.getWithParams("/Station/GetStationList", params).then(function (data) {
                    allStationList = data.Data["Stations"];

                    if (stationTypeId) {
                        $scope._stationList = global.getMatchedListByProperty(allStationList, 'StationTypeId', $scope._filter.StationTypeId);
                    }
                    else {
                        $scope._stationList = allStationList;
                    }
                });
            }

            var initRvReportGrid = function () {
                $scope.rvReportGrid_kOptions = {
                    dataSource: {
                        schema: {
                            data: function (data) {
                                return data["ReservationReportList"];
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
                                var bookedBy = ($scope._filter.BookedBy && $scope._filter.BookedBy.length) ? $scope._filter.BookedBy[0].UserId : "";
                                var params = {
                                    PageNumber: e.data.page,
                                    PageSize: e.data.pageSize,
                                    Dir: dir,
                                    Field: field,
                                    ShowAll: false,

                                    StartDate: $scope._filter.StartDate,
                                    EndDate: $scope._filter.EndDate,
                                    StationTypeId: $scope._filter.StationTypeId,
                                    LocationId: $scope._filter.LocationId,
                                    StationId: $scope._filter.StationId,
                                    Title: $scope._filter.Title,
                                    BookedBy: bookedBy,
                                    IsSettled: null,
                                    OrganizationId: $scope._filter.OrganizationId
                                };

                                API.getWithParams('/Reservation/GetReservationReportMain', params, { ShowErrorMessage: false }).then(function (data) {
                                    $scope._resReportSummary = data.Data.ReservationReportSummary;
                                    if ($scope._resReportSummary && $scope._filter.LocationId) {
                                        var location = global.getMatchedPropertyByProperty($scope._locationList, 'LocationId', $scope._filter.LocationId, null);
                                        var tempHour = parseInt($scope._resReportSummary.Hours) * 100;
                                        tempHour = tempHour / ReservationUtility.getTotalOpenHoursByDatetime($scope._filter.StartDate, $scope._filter.EndDate, location.OpeningHour, location.ClosingHour);
                                        $scope._resReportSummary.HoursUsedPercentage = tempHour;
                                    }
                                    else {
                                        $scope._resReportSummary.HoursUsedPercentage = 0;
                                    }
                                    e.success(data["Data"]);
                                }, function (err) {
                                    e.success({ "Pagination": { TotalRecords: 0 }, "ReservationReportList": [] });
                                });

                            }
                        },
                        serverPaging: true,
                        serverSorting: true
                    },
                    rowTemplate: kendo.template($("#rvReportGrid_RowTemplate").html()),
                    sortable: true,
                    pageable: {
                        pageSize: 50,
                        pageSizes: [50, 100, 200, 500],
                        refresh: true,
                        messages: {
                            itemsPerPage: ""
                        }
                    },
                    columns: [
                        {
                            title: "Title",
                            field: "Title",
                            width: 150
                        },
                        {
                            title: "Activity Area",
                            field: "StationName",
                            width: 200
                        },
                        {
                            title: "Reservation Date",
                            field: "Date",
                            width: 150
                        },
                        {
                            title: "Activity Area Type",
                            field: "StationTypeName",
                            width: 120
                        },
                        {
                            title: "Location",
                            field: "LocationName",
                            width: 150
                        },
                        {
                            title: "Hours",
                            field: "Hours",
                            width: 50
                        },
                        {
                            title: "Fee",
                            field: "TotalAmount",
                            width: 60
                        },
                        {
                            title: "Status",
                            field: "IsPaid",
                            width: 100
                        },
                        {
                            title: "Reserved By",
                            field: "ReservedBy",
                            width: 120
                        },
                        {
                            title: "Action",
                            field: "",
                            width: 80
                        }
                    ]
                };
            }
            initRvReportGrid();

            $scope.onLocationChange = function () {
                if ($scope._filter.LocationId) {
                    var tempLocation = global.getMatchedPropertyByProperty($scope._locationList, "LocationId", $scope._filter.LocationId, null);
                    if (tempLocation) {
                        $scope._stationTypeList = tempLocation.StationTypeJson;
                    }
                    if ($scope._stationTypeList.length) {
                        $scope._filter.StationTypeId = $scope._stationTypeList[0].StationTypeId;
                    }
                    getStationList($scope._filter.LocationId, $scope._filter.StationTypeId);
                }
                else {
                    getStationList();
                    $scope._filter.StationTypeId = "";
                    $scope._filter.StationId = "";
                }
            }

            $scope.onStationTypeChange = function () {
                if ($scope._filter.StationTypeId) {
                    $scope._stationList = global.getMatchedListByProperty(allStationList, 'StationTypeId', $scope._filter.StationTypeId);
                }
                else {
                    $scope._stationList = allStationList;
                }
            }

            $scope.filterReservationReport = function () {
                try {
                    $scope.rvReportGrid.dataSource.read();
                    //$("#rvReportGrid").data("kendoGrid").dataSource.read();
                } catch (e) {

                }
            };

            $scope.bookedBy_kOptions = {
                dataTextField: "Username",
                dataValueField: "UserId",
                filter: "contains",
                minLength: 3,
                dataSource: {
                    serverFiltering: true,
                    transport: {
                        read: function (e) {
                            var params = "?searchText=" + $scope._filter.BookedByName;//JSON.stringify({ searchText: $scope._filter.BookedBy || "" });
                            var config = { ShowLoader: false, ShowSuccessMessage: false, ShowErrorMessage: false };
                            API.post("/Reservation/GetReservedByLookup/" + _orgId + params, {}, config).then(function (data) {
                                e.success(data.Data);
                            }, function (data) {
                                e.error([]);
                            });
                        }
                    }
                }
            };

            $scope.printRvReport = function () {
                var queryString = "?sd=" + $scope._filter.StartDate + "&ed=" + $scope._filter.EndDate;
                window.open(baseURL + '/admin-c#/reservationReportPrint' + queryString);
            };

            $scope.exportRvReport = function (e) {
                var grid = $("#rvReportGrid").data("kendoGrid");
                grid.saveAsExcel();
            };
        }

    }]);
})(angular.module('AdminCoachModuleSPA'));