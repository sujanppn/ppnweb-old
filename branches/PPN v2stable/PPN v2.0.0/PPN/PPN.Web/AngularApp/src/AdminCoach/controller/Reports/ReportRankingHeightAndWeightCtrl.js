
(function (module) {

    module.controller('ReportRankingHeightAndWeightCtrl', ['$scope', 'API', '$compile', '$window', '$rootScope', 'SchedulerService', '$location', '$timeout', '$location',
        function ($scope, API, $compile, $window, $rootScope, SchedulerService, $location, $timeout, $location) {

            var _orgId = 0;

            if (localStorage._OrgId) {
                _orgId = localStorage._OrgId;
            }

            $scope._lookupSeasonList = [];
            $scope._lookupSeasonTeamList = [];

            $scope._listPlayerRankingHeightAndWeight = [];

            $scope.seasonId = '';
            $scope.seasonTeamId = '';
            var urlData = {};
            var isPrintReportSection = false;
            $scope.filterOptions = {};

            var init = function () {

                urlData = $location.search();
                if (window.location.href.indexOf('reportheightweightprint') > -1) {
                    isPrintReportSection = true;
                }               

                if (isPrintReportSection) {

                    $scope.filterOptions = {
                        OrganizationId: _orgId,
                        PageNumber: urlData.PN,
                        PageSize: urlData.PS,
                        Dir: urlData.D,
                        Field: urlData.F,
                        SeasonId: urlData.Si,
                        SeasonTeamId: urlData.StId,
                        PlayerId: urlData.PId,
                    };
                    
                    API.getWithParams('/report/PlayerRankingReportHeightAndWeight', $scope.filterOptions, true).then(function (data) {
                    
                        if (data !== undefined && data !== null) {
                            $scope._listPlayerRankingHeightAndWeight = data["Data"]["PlayerRankingHeightAndWeightModel"];
                        }

                    }, function (err) {
                        console.log(err);

                    });
                }

            }; init();

            if (isPrintReportSection) {
                setTimeout(function () {
                    window.print();
                }, 3000);
            }

            var getOrgSeasonList = function () {

                API.get('/Organization/getcurrentpastorgseason/' + _orgId).then(function (data) {

                    if (data.Data.length > 0) {
                        $scope._lookupSeasonList = data.Data;
                    }

                });
            };

            if (!isPrintReportSection) {

                $scope.reportPLRankingGridOptions = {
                    dataSource: {
                        schema: {
                            data: function (data) {
                                return data["PlayerRankingHeightAndWeightModel"] || [];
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
                                    OrganizationId: _orgId,
                                    PageNumber: e.data.page,
                                    PageSize: e.data.pageSize,
                                    Dir: dir,
                                    Field: field,
                                    SeasonId: $scope.seasonId,
                                    SeasonTeamId: $scope.seasonTeamId,
                                    PlayerId: '',
                                }
                                API.getWithParams('/report/PlayerRankingReportHeightAndWeight', $scope.filterOptions, true).then(function (data) {

                                    if (data !== undefined && data !== null) {
                                        $scope._listPlayerRankingHeightAndWeight = data["Data"];
                                        e.success(data["Data"]);
                                    }
                                    else {
                                        e.success({ "Pagination": { TotalRecords: 0 }, "PlayerRankingHeightAndWeightModel": [] });
                                    }

                                }, function (err) {
                                    console.log(err);
                                    e.success({ "Pagination": { TotalRecords: 0 }, "PlayerRankingHeightAndWeightModel": [] });
                                });
                            }
                        },
                        pageSize: 25,
                        serverPaging: true,
                        serverSorting: true
                    },
                    rowTemplate: kendo.template($("#reportPLRankingRowTemplate").html()),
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
                         title: "Player Name",
                         field: "PlayerName",
                         width: 200

                     }, {
                         title: "Position",
                         field: "Positions",
                         width: 100
                     },
                    {
                        title: "Height",
                        field: "Height",
                        width: 100
                    },
                    {
                        title: "Weight(Pounds)",
                        field: "Weight",
                        width: 100
                    }
                    ]
                };

                getOrgSeasonList();
            }

         

            var getSeationTeamList = function (seasonId) {
                $scope._lookupSeasonTeamList = [];
                $scope.seasonTeamId = '';
                API.get('/CoachProfile/GetMyTeams/' + _orgId + '/' + $scope.seasonId, { ShowLoader: true }).then(function (data) {


                    $scope._lookupSeasonTeamList = data.Data;

                });

            };

            $scope.changeSeasion = function (seasonId) {

                $scope.seasonId = seasonId;
                getSeationTeamList(seasonId);
                try { $scope.reportPLRankingGrid.dataSource.read(); } catch (ex) { }

            };

            $scope.changeSeasionTeam = function (seasonTeamId) {

                $scope.seasonTeamId = seasonTeamId;
                try { $scope.reportPLRankingGrid.dataSource.read(); } catch (ex) { }

            };

            $scope.printReport = function () {

                window.open(baseURL + '/admin-c#/reportheightweightprint?PN=' + $scope.filterOptions.PageNumber + '&PS=' + $scope.filterOptions.PageSize + '&D=' + $scope.filterOptions.Dir + '&F=' + $scope.filterOptions.Field + '&Si=' + $scope.filterOptions.SeasonId + '&StId=' + $scope.filterOptions.SeasonTeamId + '&PId=' + $scope.filterOptions.PlayerId, '_blank');

            };

        }]);

})(angular.module('AdminCoachModuleSPA'));
