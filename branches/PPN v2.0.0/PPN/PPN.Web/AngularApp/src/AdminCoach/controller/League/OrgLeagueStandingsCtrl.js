(function (module) {
    module.controller('OrgLeagueStandingsCtrl', ['$scope', 'API', '$timeout', 'dialogService',
        function ($scope, API, $timeout, dialogService) {

            window.document.title = "League Standings";

            var _orgId = 0;
            if (localStorage._OrgId && localStorage["_OrgId"] !== "0") {
                _orgId = localStorage._OrgId;
            }

            var _orgSeasonId = 0;
            if (localStorage['_OrgSeasonId'] && localStorage['_OrgSeasonId'] !== '0') {
                _orgSeasonId = parseInt(localStorage['_OrgSeasonId']);
            }

            $scope._searchParams = {
                SeasonId: 0,
                SeasonName: ''
            };
            $scope._searchParamsOrg = {
                OrgId: _orgId,
                OrgCode:''
            };

            //Get Org with League management
            var getLeagueOrgList = function (isInit) {
                API.get('/Organization/GetOrganizationsWithLeagueManagement').then(function (data) {

                    if (data.length > 0) {
                        $scope._lookupLeagueOrgList = data;
                    } else {
                        $scope._lookupLeagueOrgList = [];
                    }

                });

            }; getLeagueOrgList(true);

            //List out season based on org
            $scope.listSeasonsOnOrgChange = function () {
                getOrgSeasonList(true);
            };

            //Get Current and Future Season List
            var getOrgSeasonList = function (isInit) {
                API.get('/Organization/GetOrgSeasonsPublic/' + $scope._searchParamsOrg.OrgCode).then(function (data) {

                    if (data.Data.length > 0) {
                        $scope._lookupSeasonList = data.Data;

                    } else {
                        $scope._lookupSeasonList = [];
                    }

                });
               
               // initLeagueStandingsGrid();


            }; /*getOrgSeasonList(true);*/

            $scope.orgLeagueStandingBySeasonId = function () {
                
                try { $scope.orgLeagueStandingGrid.dataSource.read(); } catch (ex) { }
            };


            $scope.orgLeagueStandingBySeasonId = function () {
                initLeagueStandingsGrid();
                try { $scope.orgLeagueStandingGrid.dataSource.read(); } catch (ex) { }
            };


            var initLeagueStandingsGrid = function () {
                $scope.orgLeagueStandingGrid_kOptions = {
                    dataSource: {
                        schema: {
                            data: function (data) {

                                $scope._orgMemberShipFeeCategoryList = data['SeasonTeamStandingsList'];
                                return data['SeasonTeamStandingsList'];
                            },
                            total: function (data) {
                                return data['SeasonTeamStandingsList'].TotalRecords || 0;
                            }
                        },
                        transport: {
                            read: function (e) {
                                var dir = "";
                                var field = "";

                                if (e.data.sort && e.data.sort[0]) {
                                    field = e.data.sort[0].field;
                                    dir = e.data.sort[0].dir;
                                }

                                var params = {
                                    
                                    seasonId: $scope._searchParams.SeasonId 
                                };

                                API.getWithParams("/organization/GetOrgLeagueStandings", params, { ShowLoader: true }).then(function (data) {
                                    $scope._memberShipTotalCalcModel = data.Data['SeasonTeamStandingsList'];
                                    e.success(data.Data);
                                });

                            }
                        },
                        serverPaging: true,
                        serverSorting: false
                    },
                    pageable: {
                        pageSize: 50,
                        pageSizes: [50, 100],
                        refresh: true,
                        messages: {
                            itemsPerPage: ""
                        }
                    },
                    sortable: true,
                    columns: [
                        { field: "SeasonTeamName", title: "Team", width: 180 },
                        { field: "GamesPlayed", title: "Games Played ", width: 100 },
                        { field: "Win", title: "Win", width: 100 },
                        { field: "Loss", title: "Loss", width: 100 },

                        { field: "Tie", title: "Tie", width: 100 },
                        { field: "WinPercentage", title: "Win %", width: 100 },

                        { field: "RunsFor", title: "Runs For", width: 100 },
                        { field: "RunsAgainst", title: "Runs Against", width: 100 },
                        //{ field: "GamesBack", title: "Games Back", width: 100 },


                    ],
                    rowTemplate: kendo.template($("#orgLeagueStandingGrid_RowTemplate").html())
                };
                
            };

            var refreshGrid = function () {
                try {
                    $scope.orgLeagueStandingGrid.dataSource.read();
                } catch (e) {
                    console.log(e);
                }
            };

            
        }

    ]);
})(angular.module("AdminCoachModuleSPA"));