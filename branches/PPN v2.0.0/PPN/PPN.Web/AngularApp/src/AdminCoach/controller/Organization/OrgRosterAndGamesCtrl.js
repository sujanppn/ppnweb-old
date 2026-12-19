
(function (module) {

    module.controller('OrgRosterAndGamesCtrl', ['$scope', 'API', '$rootScope', function ($scope, API, $rootScope) {

        var _orgId = 0;
        if (localStorage._OrgId) {
            _orgId = localStorage._OrgId;
        }
        var currentSportsId = 1;
        if (localStorage._OrgSportsId) {
            currentSportsId = localStorage._OrgSportsId;
        }
        var currentSports = '';
        if (localStorage._OrgSportsName) {
            currentSports = localStorage._OrgSportsName;
        }
        $scope.sport = currentSports;

        $scope._tournamentGame = {
            TournamentSettingsId: 0,
            OrganizationId: '',
            PlayingCategoryId: 1,
            TournamentName: '',
            MaxRosterSize: 1,
            MinRosterSize: '',
            MaxGameNumber: 1,
            FinalDayGameNumber: 1,
            IsActive: false,
            SportId: currentSportsId,

            TournamentPlayerSettingsAPIModels: {

                PlayerSettings: [{
                    PositionId: '',
                    PositionName: '',
                    PlayerNumber: '',
                }]

            }
        };

        var reset = function () {
            $scope._tournamentGame = {
                TournamentSettingsId: 0,
                OrganizationId: '',
                PlayingCategoryId: 1,
                TournamentName: '',
                MaxRosterSize: 1,
                MinRosterSize: '',
                MaxGameNumber: 1,
                FinalDayGameNumber: 1,
                IsActive: false,
                SportId: 1,

                TournamentPlayerSettingsAPIModels: {

                    PlayerSettings: [{
                        PositionId: '',
                        PositionName: '',
                        PlayerNumber: '',
                    }]

                }
            };

        };

        $scope._gameRosterApproval = {
            OrganizationId: '',
            GameRosterApprovals: [],
        }

        //$scope.TournamentPlayerSettingsList = [];
        if (_orgId) {
            $scope._tournamentGame.OrganizationId = _orgId;
            $scope._gameRosterApproval.OrganizationId = _orgId;
        }

        var SetOrgIdFromLocalStorage = function () {

            $scope._tournamentGame.OrganizationId = _orgId;
            $scope._gameRosterApproval.OrganizationId = _orgId;
        };


        var GetPlayAgeLevelList = function (isTrue) {
            API.get("/OrganizationLookup/GetOrgSeasonTeamLookUpJSON?orgId=" + _orgId + "&sportsId=0&lookupFor=PLAYINGCATEGORY").then(function (data) {


                $scope.AgeLevelList = data.PLAYINGCATEGORY;
                $scope.GetPlayList = data.PLAYINGCATEGORY;
                if (isTrue) {
                    $scope._tournamentGame.PlayingCategoryId = ($scope.GetPlayList.length > 0) ? $scope.GetPlayList[0].Id : '';
                }
            });
        };
        //$scope.TournamentPlayerSettingsList = [];
        var GetTournamentPlayerSettingsList = function () {
            if (localStorage._OrgSportsId) {
                $scope._tournamentGame.SportId = localStorage._OrgSportsId;
            }

            API.get('/SportsType/GetSportPositions/' + $scope._tournamentGame.SportId, { ShowLoader: true }).then(function (data) {
                $scope.TournamentPlayerSettingsList = data;
            });
        }

        var GetTournamentAndGameList = function () {
            API.get('/OrgSettings/GetTournamentSettings/' + $scope._tournamentGame.OrganizationId + "/" + $scope._tournamentGame.SportId).then(function (data) {

                $scope.TournamentGameList = data;
                setTimeout(function () {
                    $(".panelbar").kendoPanelBar({
                        expandMode: "single"
                    });
                }, 1000);
            });
        };

        $scope.charttype = 'pie';

        $scope.SelectChartType = function () {
            GetTournamentAndGameList();
        };

        //var colorCombination = ["red", "green", "yellow", "orange", "blue", "green", "skyblue", "gray", "black", "#609", "#f03"]

        var kendoChart = function () {
            $scope.pie = {
                title: {
                    position: "bottom",
                    text: "Roster And Games"
                },
                legend: {
                    visible: false
                },
                chartArea: {
                    background: ""
                },
                seriesDefaults: {
                    labels: {
                        visible: true,
                        background: "transparent",
                        template: "#= category #: #= value#"
                    }
                },
                //seriesColors: "PositionColor",
                series: [{
                    type: "pie",
                    field: "PlayerNumber",
                    categoryField: "BodyWeight",
                    testCatagory: "PositionId",
                    colorField: "PositionColor"
                }],
                tooltip: {
                    visible: true,
                    format: "{0}"
                }
            };

            $scope.bar = {
                title: {
                    position: "bottom",
                    text: "Roster And Games"
                },
                legend: {
                    visible: false
                },
                chartArea: {
                    background: ""
                },
                seriesDefaults: {
                    labels: {
                        visible: true,
                        background: "transparent",
                        template: "#= category #: #= value#"
                    }
                },
                series: [{
                    type: "bar",
                    field: "PlayerNumber",
                    categoryField: "PositionName",
                    testCatagory: "PositionId",
                }],
                tooltip: {
                    visible: true,
                    format: "{0}"
                }
            };

            $scope.line = {
                title: {
                    position: "bottom",
                    text: "Roster And Games"
                },
                legend: {
                    visible: false
                },
                chartArea: {
                    background: ""
                },
                seriesDefaults: {
                    labels: {
                        visible: true,
                        background: "transparent",
                        template: "#= category #: #= value#"
                    }
                },
                series: [{
                    type: "line",
                    field: "PlayerNumber",
                    categoryField: "ShortName",
                    testCatagory: "PositionId",
                }],
                tooltip: {
                    visible: true,
                    format: "{0}"
                }
            };
        };

        kendoChart();

        $scope.onSeriesHover = function (e) {
            kendoConsole.log(kendo.format("event :: seriesHover ({0} : {1})", e.category, e.value));
        };



        $scope.PieRosterAndGame = function (id) {
            var config = new kendo.data.DataSource({
                transport: {
                    read: function (e) {
                        var matchedSetting = global.getMatchedPropertyByProperty($scope.TournamentGameList.TournamentsAPIModels, 'TournamentSettingsId', id, 'TournamentPlayerSettingsAPIModels');
                        e.success(matchedSetting);

                    }

                }
            });
            return config;
        }

        $scope.addTournamentGame = function () {
            reset();
            SetOrgIdFromLocalStorage();
            $scope.TournamentPlayerSettingsList = [];
            GetPlayAgeLevelList(true);
            GetTournamentPlayerSettingsList();
            $scope.TournamentPlayerSettingsList = [];
            global.slideModalShow('#AddTurnamentGameSlider', '.page-header', 'S');
        };

        $scope.AddTurnamentGameSliderCloseBtn = function () {
            global.slideModalShow('#AddTurnamentGameSlider', '.page-header', 'S');
            $('#AddTurnamentGameSlider.popupSlide').attr('size', '');
        }


        $scope.AddTurnamentGameSliderCompExp = function () {
            global.slideModalMinMax('#AddTurnamentGameSlider', '.page-header', 'S');

        }



        $scope.saveTournament = function (addUpdateFlage) {

            if ($scope._tournamentGame.TournamentSettingsId != 0) {
                $scope._tournamentGame.TournamentPlayerSettingsAPIModels = {};
            }
            $scope._tournamentGame.TournamentPlayerSettingsAPIModels.PlayerSettings = [];
            angular.forEach($scope.TournamentPlayerSettingsList, function (objData, key) {
                $scope._tournamentGame.TournamentPlayerSettingsAPIModels.PlayerSettings.push({
                    PositionId: objData.Id,
                    PlayerNumber: objData.PlayerNumber,
                });
            });

            API.post('/OrgSettings/SaveTournamentSettings', JSON.stringify($scope._tournamentGame)).then(function (data) {
                GetTournamentAndGameList();
                reset();

                if (addUpdateFlage === 'add') {
                    global.slideModalShow('#AddTurnamentGameSlider', '.page-header', 'S');
                    $('#AddTurnamentGameSlider.popupSlide').attr('size', '');
                }
                else {
                    global.slideModalShow('#UpdateTurnamentGameSlider', '.page-header', 'S');
                    $('#UpdateTurnamentGameSlider.popupSlide').attr('size', '');
                }

            });
        }

        //$scope.changeFun = function (val)
        //{
        //    for(var i=0; i<$scope.TournamentPlayerSettingsList.length; i++)
        //    {
        //        $scope.TournamentPlayerSettingsList[i].PlayerNumber = val;
        //    }
        //}


        $scope.UpdateTournamentGames = function (item) {
            $scope.TournamentPlayerSettingsList = [];
            item.SportId = $scope._tournamentGame.SportId;
            angular.copy(item, $scope._tournamentGame);
            GetPlayAgeLevelList(false);
            //$scope.charttype = 'bar';
            angular.forEach(item.TournamentPlayerSettingsAPIModels, function (obj, key) {
                $scope.TournamentPlayerSettingsList.push({
                    Id: obj.PositionId,
                    Value: obj.PositionName,
                    PositionName: obj.PositionName,
                    PositionId: obj.PositionId,
                    PlayerNumber: obj.PlayerNumber,
                    PositionColor: obj.PositionColor,
                    IsActive: obj.IsActive,
                });
            });

            //try { $scope.refChart.dataSource.read(); } catch (ex) { }

            // kendoChart();

            global.slideModalShow('#UpdateTurnamentGameSlider', '.page-header', 'L');

        };

        $scope.UpdateTurnamentGameSliderCloseBtn = function () {
            global.slideModalShow('#UpdateTurnamentGameSlider', '.page-header', 'S');
            $('#UpdateTurnamentGameSlider.popupSlide').attr('size', '');
        }


        $scope.UpdateTurnamentGameSliderCompExp = function () {
            global.slideModalMinMax('#UpdateTurnamentGameSlider', '.page-header', 'S');

        }

        $scope.saveApproveRosters = function () {

            angular.forEach($scope.TournamentGameList.GameRosterApprovals, function (obj, key) {


            });

            API.post('/OrgSettings/SaveTournamentSettings', JSON.stringify($scope._tournamentGame)).then(function (data) {

            });
        };

        $scope.saveApproveGameRoster = function () {

            $scope._gameRosterApproval.GameRosterApprovals = [];
            angular.forEach($scope.TournamentGameList.GameRosterApprovals, function (data, key) {
                $scope._gameRosterApproval.GameRosterApprovals.push(data);

            });
            API.post('/OrgSettings/SaveRosterApprovals', JSON.stringify($scope._gameRosterApproval)).then(function (data) {
                GetTournamentAndGameList();
            });
        };

        $rootScope.getRosterAndGame = function () {
            GetTournamentAndGameList();
        };
    }]);

})(angular.module('AdminCoachModuleSPA'));