
(function (module) {

    module.controller('ReportRankingBiometricCtrl', ['$scope', 'API', '$compile', '$window', '$rootScope', '$location', '$timeout',
        function ($scope, API, $compile, $window, $rootScope, $location, $timeout) {

            var _orgId = 0;

            if (localStorage._OrgId) {
                _orgId = localStorage._OrgId;
            }

            $scope._lookupSeasonList = [];
            $scope._lookupSeasonTeamList = [];
            $scope._listPlayerRankingBiometrics = [];

            $scope.seasonId = '';
            $scope.seasonTeamId = '';

            var urlData = {};
            var isPrintReportSection = false;

            $scope.filterOptions = {};

            var init = function () {

                urlData = $location.search();
                if (window.location.href.indexOf('reportbiometricsprint') > -1) {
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

                    API.getWithParams('/report/PlayerRankingReportBiometrics', $scope.filterOptions, true).then(function (data) {
                    
                        if (data !== undefined && data !== null) {
                            $scope._listPlayerRankingBiometrics = data["Data"]["PlayerRankingBiometrics"];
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

            if (!isPrintReportSection) {
                $scope.rptPLRankingBiometricGridOptions = {
                    dataSource: {
                        schema: {
                            data: function (data) {
                                return data["PlayerRankingBiometrics"] || [];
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
                                };

                                API.getWithParams('/report/PlayerRankingReportBiometrics', $scope.filterOptions, true).then(function (data) {

                                    if (data !== undefined && data !== null) {

                                        e.success(data["Data"]);
                                    }
                                    else {
                                        e.success({ "Pagination": { TotalRecords: 0 }, "PlayerRankingBiometrics": [] });
                                    }

                                }, function (err) {
                                    console.log(err);
                                    e.success({ "Pagination": { TotalRecords: 0 }, "PlayerRankingBiometrics": [] });
                                });
                            }
                        },
                        pageSize: 25,
                        serverPaging: true,
                        serverSorting: true
                    },
                    rowTemplate: kendo.template($("#rptPLRankingBiometricRowTemplate").html()),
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
                         title: "Wingspan",
                         field: "Wingspan",
                         width: 200
                     },
                    {
                        title: "Body Fat %",
                        field: "BodyFatPercentage",
                        width: 200
                    },
                    {
                        title: "HR (bpm)",
                        field: "HeartRate",
                        width: 200
                    }
                    ]
                };
            }



            var getOrgSeasonList = function () {

                API.get('/Organization/getcurrentpastorgseason/' + _orgId).then(function (data) {

                    if (data.Data.length > 0) {
                        $scope._lookupSeasonList = data.Data;
                    }

                });
            }; getOrgSeasonList();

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
                try { $scope.rptPLRankingBiometricGrid.dataSource.read(); } catch (ex) { }

            };

            $scope.changeSeasionTeam = function (seasonTeamId) {

                $scope.seasonTeamId = seasonTeamId;
                try { $scope.rptPLRankingBiometricGrid.dataSource.read(); } catch (ex) { }

            };


            $scope.printReport = function () {
                window.open(baseURL + '/admin-c#/reportbiometricsprint?PN=' + $scope.filterOptions.PageNumber + '&PS=' + $scope.filterOptions.PageSize + '&D=' + $scope.filterOptions.Dir + '&F=' + $scope.filterOptions.Field + '&Si=' + $scope.filterOptions.SeasonId + '&StId=' + $scope.filterOptions.SeasonTeamId + '&PId=' + $scope.filterOptions.PlayerId, '_blank');
            };

        }]);

})(angular.module('AdminCoachModuleSPA'));


