
(function (module) {

    module.controller('EvaluationListReportPlayerCtrl', ['$scope', 'API', '$location', '$compile', 'localStorageService','$timeout',
        function ($scope, API, $location, $compile, localStorageService, $timeout) {

            document.title = "Evaluation Report";
            var _orgId = 0;
            $scope._org = {
                Name: "",
                Logo: ""
            };
            var myUserId = localStorageService.userId;
            var mySportsId = localStorageService.getCurrentSport().SportsId;
            
            var date = new Date();
            var currentDate = (date.getMonth() + 1) + '/' + date.getDate() + '/' + date.getFullYear();

            var d = new Date(); // today!
            var x = 60; // go back 30 days!
            d.setDate(d.getDate() - x);

            var startdate = (d.getMonth() + 1) + '/' + d.getDate() + '/' + d.getFullYear();

            $scope.FilterModel = {
                SearchText: '',
                StartDate: startdate,
                EndDate: currentDate
            };

            var getTryOutReportGridOptions = function () {

                $scope.tryOutReportGridOptions = {
                    dataSource: {
                        schema: {
                            data: function (data) {
                                return data["PlayerLatestEvaluationModel"];
                            },
                            total: function (data) {
                                try {
                                    return data["pagination"].TotalRecords;
                                } catch (e) {
                                    return 0;
                                }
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
                                    UserId: myUserId,
                                    SportsId: mySportsId,
                                    PageNumber: e.data.page,
                                    PageSize: e.data.pageSize,
                                    Dir: dir,
                                    Field: field,
                                    SearchText: $scope.FilterModel.SearchText,
                                    StartDate: $scope.FilterModel.StartDate,
                                    EndDate: $scope.FilterModel.EndDate,
                                    UserTimezone: global.userTimezoneOffset
                                };

                                API.getWithParams('/Scheduler/GetPlayerEvaluationList', filterOptions, { ShowLoader: true }).then(function (data) {
                                    data = data.Data;
                                    if (data) {
                                        e.success(data);
                                    }
                                    else {
                                        e.success({ "pagination": { TotalRecords: 0 }, "PlayerLatestEvaluationModel": [] });
                                    }
                                }, function (err) {
                                    e.success({ "pagination": { TotalRecords: 0 }, "PlayerLatestEvaluationModel": [] });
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
                    columns: [
                        { field: "TryoutId", title: "TryoutId", hidden: true },
                        { field: "EventTitle", title: "Title",width:200 },
                        { field: "StartDate", title: "Event Date", width: 100 },
                        { field: "EventLocation", title: "Location", width: 250 },
                        { field: "OfferedDate", title: "Offered Date", hidden: true },
                        { field: "OrgName", title: "Org Name", hidden: true },
                        { field: "OrgCity", title: "Org City", hidden: true },
                        { field: "OrgState", title: "Org State", hidden: true },
                        { field: "EvaluationAverage", title: "Evaluation Average", hidden: true },
                        { field: "TotalScore", title: "Total Score", hidden: true },
                        { field: "AverageScore", title: "Average Score", hidden: true }
                    ],
                    rowTemplate: function (dataItem) {
                        var template = "<tr>" +
                        "<td ng-click='getEvalReportByPlayer(dataItem)'><a href='javascript:void(0)'>{{dataItem.EventTitle}}</a></td>" +
                        "<td>{{dataItem.StartDate | date:'MM/dd/yyyy' : 'UTC'}}</td>" +
                        "<td>{{dataItem.EventLocation}}</td>" +
                        "</tr>";
                        return template;
                    }
                };
            };

            var reloadTryOutReportGrid = function () {
                try { $scope.tryOutReportGridName.dataSource.read(); } catch (ex) { }
            }

            var getReportData = function () {
                getTryOutReportGridOptions();
            };
            getReportData();

            $scope.reloadtryOutReportGrid = function () {
                try { $scope.tryOutReportGridName.dataSource.read(); } catch (ex) { }
            }

            $scope.getEvalReportByPlayer = function (evt) {
                if (!evt || !evt.TryoutId || !evt.EventMetaId) {
                    return;
                }

                var params = {
                    UserId: myUserId,
                    TryoutId: evt.TryoutId,
                    EventMetaId: evt.EventMetaId,
                    EventTitle: evt.EventTitle,
                    StartDate: evt.StartDate,
                    EndDate: evt.EndDate,
                    OrgName: evt.OrgName,
                    OrgId: evt.OrganizationId
                }

                $scope.$broadcast("EvalReportByPlayer", params);
            }
            
        }]);


})(angular.module('PlayerModuleSPA'));