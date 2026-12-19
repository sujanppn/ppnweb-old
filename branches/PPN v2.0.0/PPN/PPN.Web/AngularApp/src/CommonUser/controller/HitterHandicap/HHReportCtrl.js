(function (module) {

    module.controller('HHReportCtrl', ['$scope', 'API', 'FileReaderJS', '$upload', 'inform', 'blockUI', '$timeout', '$window', '$location', 'localStorageService', '$rootScope', '$compile', '$http', '$filter',
        function ($scope, API, FileReaderJS, $upload, inform, blockUI, $timeout, $window, $location, localStorageService, $rootScope, $compile, $http, $filter) {

            var date = new Date();
            var currentDate = (date.getMonth() + 1) + '/' + date.getDate() + '/' + date.getFullYear();

            var d = new Date(); // today!
            var x = 30; // go back 30 days!
            d.setDate(d.getDate() - x);
            var startdate = (d.getMonth() + 1) + '/' + d.getDate() + '/' + d.getFullYear();

            $scope.addPlayer = {};

            $scope.FilterModel = {
                SearchText: '',
                StartDate: startdate,
                EndDate: currentDate,
                ShowEvaluationPoint: false
            };

            var init = function () {
                $scope._eventDtl = {
                    EventHHTitle: '',
                    EventHHDate: '',
                    EventMetaId: 0
                };
            };
            init();

            var _orgId = 0;
            var _sportsId = 0;
            var _userType = localStorage['_UserType'];

            $scope._userId = localStorage['_UserId'];

            if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                _orgId = localStorage['_OrgId'];
            }

            if (localStorage['_SelectedSportsId'] && localStorage['_SelectedSportsId'] !== '0') {
                _sportsId = localStorage['_SelectedSportsId'];
            }

            var playerGridColumns = [];
            $scope._showllAllPlayerFlag = false;

            var initPlayerGridColumns = function () {
                playerGridColumns = [
                    { field: "PlayerName", title: "Player", width: 150, id: "Player" },
                    { field: "BirthDate", title: "Birth Date", width: 80, id: "BirthDate" },
                    { field: "GradYear", title: "Grad Year", width: 35, id: "GradYear" },
                    { field: "UserEmail", title: "Email", width: 180, id: "Email" },
                    { field: "PhoneNumber", title: "Phone", width: 100, id: "Phone" },
                    { field: "Total Velocity", title: "Total Velocity", width: 100, id: "TotalVelo" },
                    { field: "OverAll HH", title: "Overall HH", width: 100, id: "OverAllHH" }
                ];
            };
            initPlayerGridColumns();


            var getHHReportGridOptions = function () {

                var column = [];

                if (_userType === "Coach") {
                    column = [];
                    column.push(
                        { field: "EventTitle", title: "Title", width: 200 },
                        { field: "StartDate", title: "Event Date", width: 100 },
                        { field: "Location", title: "Location", width: 250 },
                    );
                }

                if (_userType === "Player") {
                    column = [];
                    column.push(
                        { field: "EventTitle", title: "Title", width: 200 },
                        { field: "StartDate", title: "Event Date", width: 100 },
                        { field: "Location", title: "Location", width: 250 },
                        { field: "TotalVelo", title: "Total Velocity", width: 100 },
                        { field: "OverAllHH", title: "Overall HH", width: 100 }
                    );
                }



                $scope.HHReportGridOptions = {
                    dataSource: {
                        schema: {
                            data: function (data) {
                                //console.log(JSON.stringify(data));
                                return data["Data"];
                            },
                            total: function (data) {
                                try {
                                    return data["Pagination"].TotalRecords;
                                } catch (e) {
                                    console.log(e);
                                    return 0;
                                }
                            }
                        },
                        transport: {
                            read: function (e) {
                                var dir = "asc";
                                var field = "EventTitle";
                                if (e.data.sort !== undefined && e.data.sort[0] !== undefined) {
                                    field = e.data.sort[0].field;
                                    dir = e.data.sort[0].dir;
                                }
                                var filterOptions = {
                                    OrganizationId: _orgId,
                                    PageNumber: e.data.page,
                                    PageSize: e.data.pageSize,
                                    SportsId: _sportsId,
                                    SearchText: $scope.FilterModel.SearchText,
                                    StartDate: $scope.FilterModel.StartDate,
                                    EndDate: $scope.FilterModel.EndDate,
                                    TimeZoneIdentifier: global.userTimezoneOffset,
                                    ShowAll: false
                                };
                                API.getWithParams('/HitterHandicap/HitterHandicapEventListGet', filterOptions, { ShowLoader: true }).then(function (data) {
                                    if (data && data.Data) {
                                        e.success(data);
                                    }
                                    else {
                                        e.success({ "Pagination": { TotalRecords: 0 }, "Data": [] });
                                    }
                                }, function (err) {
                                    e.success({ "Pagination": { TotalRecords: 0 }, "Data": [] });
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
                    sortable: true,
                    groupable: false,
                    pageSize: 20,
                    columns: column,
                    rowTemplate: function (dataItem) {
                        var template = "<tr>" +
                            "<td ng-click='getPlayerList(dataItem)'><a href='javascript:void(0)'>{{dataItem.EventTitle}}</a></td>" +
                            "<td>{{dataItem.StartDate | date:'MM/dd/yyyy' : 'UTC'}}</td>" +
                            "<td>{{dataItem.Location}}</td>";

                        if (_userType === "Player") {
                            template += "<td>{{dataItem.TotalVelo}}</td>" + "<td>{{dataItem.OverAllHH}}</td>";
                        }

                        template += "</tr>";
                        return template;
                    }
                };
            };

            getHHReportGridOptions();
            $scope.reloadHHReportGrid = function () {
                try { $scope.HHReportGridName.dataSource.read(); } catch (ex) {
                    console.log(ex);
                }
            };

            $scope.getPlayerList = function (eventInfo) {
                $scope._eventDtl.EventMetaId = eventInfo.EventMetaId;
                $scope._eventDtl.EventTitle = eventInfo.EventTitle;
                $scope.startDateOnPlayer = eventInfo.StartDate;
                $scope.eventLocation = eventInfo.Location;
                if (_userType === 'Coach') {
                    generatePlayerGridColumns();
                    global.slideModalShow('#HHRptPlayerLst', '.page-header', 'L');
                } else {
                    $scope.getCurrentPlayer($scope._eventDtl.EventMetaId, $scope._userId);
                }
            };

            $scope.HHRptPlayerGridOptions = {
                dataSource: {
                    schema: {
                        data: function (data) {
                            return data["HHPlayerList"];
                        },
                        total: function (data) {
                            return data["HHPlayerList"] ? data["HHPlayerList"].length : 0;
                        }
                    },
                    transport: {
                        read: function (e) {
                            var dir = "";
                            var field = "";
                            if (e.data.sort !== undefined && e.data.sort[0] !== undefined) {
                                field = e.data.sort[0].field;
                                dir = e.data.sort[0].dir;
                            }
                            var filterOptions = {
                                EventMetaId: $scope._eventDtl.EventMetaId,
                                PageNumber: e.data.page,
                                PageSize: e.data.pageSize,
                                Dir: dir,
                                Field: field,
                                ShowAll: false
                            };
                            API.getWithParams('/HitterHandicap/HitterHandicapPlayerListGet', filterOptions, { ShowLoader: true }).then(function (data) {
                                data = data.Data;
                                if (data) {
                                    e.success(data);
                                }
                                else {
                                    e.success({ "Pagination": { TotalRecords: 0 }, "HHPlayerList": [] });
                                }
                            });
                        }
                    },
                    pageSize: 50,
                    serverPaging: false,
                    serverSorting: false
                },
                pageable: {
                    pageSize: 50,
                    pageSizes: [50, 200, 500, 1000],
                    refresh: true,
                    messages: {
                        itemsPerPage: ""
                    }
                },
                scrollable: true,
                sortable: true,
                groupable: false,
                pageSize: 20,
                columns: playerGridColumns,
                rowTemplate: function (dataItem) {
                    var template = "<tr>" +
                        "<td class='cursorPointer' ng-click='getCurrentPlayer(_eventDtl.EventMetaId, dataItem.UserId)'><a href='javascript:void(0)'>{{dataItem.PlayerName}}</a></td>" +
                        "<td>{{dataItem.BirthDate | date: 'MM/dd/yyyy' : 'UTC'}}</td>" +
                        "<td>{{dataItem.GradYear}}</td>" +
                        "<td>{{dataItem.UserEmail}}</td>" +
                        "<td>{{dataItem.PhoneNumber | phoneNumber}}</td>" +
                        "<td>{{dataItem.TotalVelo}}</td>"
                        + "<td>{{dataItem.OverAllHH}}</td>";
                    return template;
                }
            };


            $scope.getCurrentPlayer = function (eventMetaId, playerId) {
                $scope.playerUserId = playerId;
                $scope._eventDtl.EventMetaId = eventMetaId;
                $scope.$broadcast('OpenHHRptPlayerSlider', { EventMetaId: eventMetaId, PlayerId: playerId });
            };

            $scope.PrintPlayerRpt = function (eventMetaId, playerId) {
                $scope.$broadcast('PrintPlayerRpt', { EventMetaId: eventMetaId, UserId: playerId });
            };

            var generatePlayerGridColumns = function () {
                initPlayerGridColumns();
                var title = "";
                var gridHtml =
                    '<div class="table-responsive gridTable">' +
                    '<div class="maingrid" kendo-grid="HHReportGrid" k-options="HHRptPlayerGridOptions"></div>' +
                    '</div>';
                var elem = $("#HHPlayerGridWrapper");
                elem.html('').append(gridHtml);
                $compile(elem.contents())($scope);
            };

            $scope.HHRptPlayerLstCloseBtn = function () {
                $scope.playerUserId = null;
                global.slideModalShow('#HHRptPlayerLst', '.page-header', 'L');
                $('#HHRptPlayerLst.popupSlide').removeAttr('size');
            };

            $scope.HHRptPlayerLstCompExp = function () {
                global.slideModalMinMax('#HHRptPlayerLst', '.page-header', 'L');
            };

            $scope.HHRptPlayerPrintCloseBtn = function () {
                $scope.playerUserId = null;
                global.slideModalShow('#HHRptPlayerPrint', '.page-header', 'L');
                $('#HHRptPlayerPrint.popupSlide').removeAttr('size');
            };

            $scope.OpenHitterHandicapPageSlider = function () {
                global.slideModalShow('#hitterHandicapSlider', '.page-header', 'F');
            };
            $scope.hitterHandicapSliderCloseBtn = function () {
                global.slideModalShow('#hitterHandicapSlider', '.page-header', 'F');
            };

            $scope.HHRptPlayerPrintCompExp = function () {
                global.slideModalMinMax('#HHRptPlayerPrint', '.page-header', 'L');
            };

        }]);
})(angular.module('HitterHandicapModule'));

