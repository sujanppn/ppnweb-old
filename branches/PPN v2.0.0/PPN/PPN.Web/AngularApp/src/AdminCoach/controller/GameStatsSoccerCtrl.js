

(function (module) {

    module.controller('GameStatsSoccerCtrl', ['$scope', 'API', '$location', '$timeout', 'ServicesForScheduleDate', '$rootScope',
    function ($scope, API, $location, $timeout, ServicesForScheduleDate, $rootScope) {

        var dummyUserPhoto = baseURL + '/Content/assets/images/ppn/user.jpg';
        var dummyTeamLogoURL = baseURL + '/Content/images/dummy-team-img.jpg';

        //Check org sports
        $scope._sportsName = '';
        if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
            $scope._sportsName = localStorage._OrgSportsName;
        }

        var _currentOpponentTeamId = 0;
        $scope.initialVal = 0;

        if ($scope.initialVal == 0) {
            ServicesForScheduleDate.setStartDate('');
        }

        $scope.isShowStatsPart = false;
        $scope.PlayerInfo = {};
        $scope.GameStatistic = {};

        var chkfirst = 0;

        var SelectedSeasonTeamId = 0;
        var SelectedEventMetaId = 0;

        var tempPlayerStatId = 0;

        $scope.ArrivalTime = [];
        $scope.IsComment = false;
        $scope._selectedPlayer = null;

        $scope.yellowCards = [{ label: "YC", state: false }, { label: "YC", state: false }];
        $scope.redCards = [{ label: "RC", state: false }];

        $scope.toggleYellowCards = function () {
            this.y.state = !this.y.state;
            if (!$scope.GameStatistic.YellowCards) {
                $scope.GameStatistic.YellowCards = 0;
            }
            if (this.y.state) {
                $scope.GameStatistic.YellowCards += 1;
            }
            else {
                $scope.GameStatistic.YellowCards -= 1;
            }
        };

        $scope.toggleRedCards = function () {
            this.r.state = !this.r.state;
            if (!$scope.GameStatistic.RedCards) {
                $scope.GameStatistic.RedCards = 0;
            }
            if (this.r.state) {
                $scope.GameStatistic.RedCards += 1;
            }
            else {
                $scope.GameStatistic.RedCards -= 1;
            }
        };
       
        var GetGameRosterTeamScore = function () {
            API.get('/gamemanagement/GetGameRosterTeamScore/' + SelectedEventMetaId).then(function (data) {



                $scope.GameStat = data.Data;


                console.log(JSON.stringify($scope.GameStat));
                
                if ($scope.GameStat) {

                    _currentOpponentTeamId = $scope.GameStat.OpponentTeamId;

                    if (!$scope.GameStat.TeamImage) {
                        $scope.GameStat.TeamImage = dummyTeamLogoURL;
                    }
                    if ($scope.GameStat.IsHomeGame === null || typeof $scope.GameStat.IsHomeGame === 'undefined' || $scope.GameStat.IsHomeGame === '') {
                        $scope.GameStat.IsHomeGame = true;
                    }
                    if (data.Data.SeasonTeamId && data.Data.SeasonTeamId !== '0' && data.Data.GameRosterStatus == 'A') {
                        //slideOn('#GameStat', '.page-header');
                        global.slideModalShow('#GameStat', '.page-header');
                        $('.slider-overlay').css({ 'display': 'block' });
                    } else {
                        chkfirst = 0;
                        if (!data.Data.SeasonTeamId && data.Data.SeasonTeamId !== '0' && data.Data.GameRosterStatus !== 'A') {
                            alert("Game roster and season team not set yet !");
                            $scope.initialVal = 0;
                            location.hash = /gamemanagement/;
                            return;

                        } else if (data.Data.SeasonTeamId && data.Data.SeasonTeamId == '0' && data.Data.GameRosterStatus !== 'A') {
                            alert("Game roster not approved yet !");
                            $scope.initialVal = 0;
                            location.hash = /gamemanagement/;
                            return;

                        } else if (data.Data.GameRosterStatus == 'A' && !data.Data.SeasonTeamId && data.Data.SeasonTeamId !== '0') {
                            alert("Season team not set yet !");
                            $scope.initialVal = 0;
                            location.hash = /gamemanagement/;
                            return;

                        } else if (data.Data.GameRosterStatus !== 'A' && data.Data.SeasonTeamId && data.Data.SeasonTeamId !== '0') {
                            alert("Game roster not approved yet !");
                            $scope.initialVal = 0;
                            location.hash = /gamemanagement/;
                            return;
                        }

                    }

                    if ($scope.GameStat.TeamScore == '' || $scope.GameStat.TeamScore == null || $scope.GameStat.TeamScore == 0) {
                        $scope.GameStat.TeamScore = 0;
                    }

                    if ($scope.GameStat.OpponentScore == '' || $scope.GameStat.OpponentScore == null || $scope.GameStat.OpponentScore == 0) {
                        $scope.GameStat.OpponentScore = 0;
                    }
                } else {
                    location.hash = /gamemanagement/;
                    chkfirst = 0;
                    $scope.initialVal = 0;
                }

            });
        };
        var GetGameRosterLineUpCardPlayer = function (eventMetaId) {
            API.get('/organization/GetGameRosterLineUpCard/' + eventMetaId).then(function (data) {
                
                $scope.dummyUserPhotoD = dummyUserPhoto;
                if (data.Data != null && data.Data.length > 0) {
                    $scope.LineUpPlayerList = data.Data;

                    $scope._selectedPlayer = $scope.LineUpPlayerList[0];

                    $scope.PlayerInfo.Pid = $scope.LineUpPlayerList[0].PlayerId;
                    $scope.PlayerInfo.PName = $scope.LineUpPlayerList[0].UserFullName;
                    $scope.PlayerInfo.PositionName = $scope.LineUpPlayerList[0].PositionName;
                    $scope.PlayerInfo.JerseyNumber = $scope.LineUpPlayerList[0].JerseyNumber;

                    if ($scope.LineUpPlayerList[0].UserProfileImage !== '' && $scope.LineUpPlayerList[0].UserProfileImage !== null) {
                        $scope.UserProfileImageSelected = $scope.LineUpPlayerList[0].UserProfileImage;

                    } else {
                        $scope.UserProfileImageSelected = dummyUserPhoto;
                    }
                    if ($scope.PlayerInfo.Pid != 0 && $scope.PlayerInfo.Pid != null) {
                        GetPlayerGameStatData();
                    }

                    setTimeout(function () {

                        $('.pl-list').removeClass('active');
                        $('#gameStat-' + $scope.LineUpPlayerList[0].PlayerId).addClass('active');
                    }, 0);
                }
                else {
                    $scope.LineUpPlayerList = [];
                    tempPlayerStatId = 0;
                    $scope.GameStatistic = {};
                    $scope.IsComment = false;
                    $scope.yellowCards[0].state = false;
                    $scope.yellowCards[1].state = false;
                    $scope.redCards[0].state = false;
                }

            });

        };

        var init = function () {

            path = $location.search();
            // eventId/:gameTitle/:seasonTeamId         
            if (path.eventId && path.stId && path.title && path.eventId != 0) {
                $scope.initialVal = 1;
                if ($scope._sportsName == 'soccer') {
                    if (chkfirst == 0) {
                        SelectedEventMetaId = path.eventId;
                        SelectedSeasonTeamId = path.stId;
                        GetGameRosterLineUpCardPlayer(path.eventId);
                        $scope.GameTitle = path.title;
                        GetGameRosterTeamScore();
                        chkfirst = 1;
                    }
                }
            } else {
               // alert('else');
                $scope.chkfirst = 0;
                $scope.initialVal = 0;
                location.hash = /gamemanagement/;
                return;
            }

        };
        init();

        //Start Player Game Stat(1st page)
        $rootScope.goToStatDialog = function (gameTitle, eventMetaId, seasonTeamId,data) {

            console.log(data);
            if (!eventMetaId)
            {
                eventMetaId = data.recurrenceId;
            }

            var dateForCalendar = ServicesForScheduleDate.getStartDate();

            if ($scope._sportsName == 'soccer') {
                $scope.initialVal = 1;
                var redirect = '/gamemanagement/' + '?eventId=' + eventMetaId + '&title=' + gameTitle + '&stId=' + seasonTeamId + '&cData=' + dateForCalendar;
                $location.url(redirect);

            }
        };

        window.onhashchange = function (e) {

            var oldUrl = e.oldURL;

            var str = window.location.href;
            var n = str.indexOf("eventId");
            var nvold = oldUrl.indexOf("gameroster");

            if (n != -1) {

                if (nvold == -1) {
                    init();
                }
            }
            else {
                var nv = oldUrl.indexOf("gameroster");

                if (nv == -1) {

                    if ($scope.initialVal !== 0) {
                        chkfirst = 0;
                        global.slideModalShow('#GameStat', '.page-header');
                        $('#GameStat.popupSlide').removeAttr('size');
                        $('.slider-overlay').css({ 'display': 'none' });
                        $('body').removeClass("affix");
                    }
                }
            }
        };

        $scope.getPlayerData = function (player, e) {
            
            $scope._selectedPlayer = player;

            $scope.PlayerInfo.PName = player.UserFullName;
            $scope.PlayerInfo.Pid = player.PlayerId;
            $scope.PlayerInfo.PositionName = player.PositionName;
            $scope.PlayerInfo.JerseyNumber = player.JerseyNumber;

            if (player.UserProfileImage) {
                $scope.UserProfileImageSelected = player.UserProfileImage;
            }
            else {
                $scope.UserProfileImageSelected = dummyUserPhoto;
            }
            GetPlayerGameStatData();

            $('.pl-list').removeClass('active');
            $(e.target).closest('.pl-list').addClass('active');
        }

        $scope.SavePlayerGameStat = function () {
            if (!$scope.PlayerInfo.Pid) {
                return;
            }

            $scope.GameStatistic.PlayerId = $scope.PlayerInfo.Pid;

            $scope.GameStatistic.GameRosterId = SelectedEventMetaId;

            if (tempPlayerStatId > 0) {
                $scope.GameStatistic.SoccerPlayerStatId = tempPlayerStatId;
            } else {

                $scope.GameStatistic.SoccerPlayerStatId = 0;
            }

            API.post('/gamemanagement/UpdateRosterPlayerSoccerStats', JSON.stringify($scope.GameStatistic)).then(function (data) {

            });
        };

        var GetPlayerGameStatData = function () {

            API.get('/gamemanagement/GetRosterSoccerStats/' + SelectedEventMetaId + '/' + $scope.PlayerInfo.Pid).then(function (data) {
                
                if (data.Data != null) {
                    $scope.GameStatistic = data.Data;
                    
                    tempPlayerStatId = data.Data.SoccerPlayerStatId;
                    if ($scope.GameStatistic.Comments) {
                        $scope.IsComment = true;
                    }

                    if ($scope.GameStatistic.RedCards == 1) {
                        $scope.redCards[0].state = true;
                    }
                    else {
                        $scope.redCards[0].state = false;
                    }

                    if ($scope.GameStatistic.YellowCards == 1) {
                        $scope.yellowCards[0].state = true;
                    }
                    else if ($scope.GameStatistic.YellowCards == 2) {
                        $scope.yellowCards[0].state = true;
                        $scope.yellowCards[1].state = true;
                    }
                    else {
                        $scope.yellowCards[0].state = false;
                        $scope.yellowCards[1].state = false;
                    }

                    console.log($scope.GameStatistic);
                }
                else {
                    tempPlayerStatId = 0;
                    $scope.GameStatistic = {};
                    $scope.IsComment = false;
                    $scope.yellowCards[0].state = false;
                    $scope.yellowCards[1].state = false;
                    $scope.redCards[0].state = false;
                }
            });

        };

        $rootScope.GameStatCloseBtn = function () {
            chkfirst = 0;
            location.hash = /gamemanagement/;
        };

        $rootScope.GameStatCompExp = function () {
            global.slideModalMinMax('#GameStat', '.page-header');
        };

        $scope.changeLineUp = function () {
            var redirect = '/gamerostersoccer?eid=' + SelectedEventMetaId + '&sid=' + SelectedSeasonTeamId;
            $location.url(redirect);
        };

        $scope.ShowCommentTextBox = function () {
            if ($scope.IsComment) {
                $scope.IsComment = false;
            } else {
                $scope.IsComment = true;
            }
        };

        //End Player Game Stat(1st page)

        //Team Score (2nd page start)

        $scope.GameStat = {};
        $rootScope.setTeamScoreOpenSlider = function () {
            getGameTypeLookup();
            getArrivalTimeLookup();

            global.slideModalShow('#TeamOpponentScore', '.page-header', 'S');

        };

        var getGameTypeLookup = function () {
            API.get('/CommonLookup/GetGeneralLookupJSON/' + "GameType", { ShowLoader: true }).then(function (data) {

                $scope.GameType = data.GAMETYPE;
                $scope.GameStat.GameTypeId = $scope.GameType[0].Id;
            });
        };

        var getArrivalTimeLookup = function () {
            API.get('/CommonLookup/GetGeneralLookupJSON/ArrivalTime').then(function (data) {

                var tempArrivalTime = [];
                var NoArrivalTime = {
                    "Id": 0,
                    "Value": "No Arrival Time"
                }
                tempArrivalTime.push(NoArrivalTime);
                angular.forEach(data.ARRIVALTIME, function (item) {
                    tempArrivalTime.push(item);
                });
                $scope.ArrivalTimeArray = tempArrivalTime;

            });

        };

        $scope.SaveGameStatTeamScore = function (GameStat) {

            $scope.GameStat.OrganizationId = $scope._orgIdroot;
            $scope.GameStat.OpponentTeamId = _currentOpponentTeamId;


            API.post('/gamemanagement/GameRosterTeamScoreUpdate', JSON.stringify($scope.GameStat)).then(function (data) {
                global.slideModalShow('#TeamOpponentScore', '.page-header');
                $('#TeamOpponentScore.popupSlide').removeAttr('size');
            });
        };
        
        function getIndexOf(arr, val, prop) {
            var l = arr.length,
              k = 0;
            for (k = 0; k < l; k = k + 1) {
                if (arr[k][prop] === val) {
                    return k;
                }
            }
            return false;
        };

        $rootScope.TeamOpponentScoreCloseBtn = function () {
            //slideOn('#TeamOpponentScore', '.page-header');

            global.slideModalShow('#TeamOpponentScore', '.page-header');
            $('#TeamOpponentScore.popupSlide').removeAttr('size');
        };

        $rootScope.TeamOpponentScoreCompExp = function () {

            //slideExpand('#TeamOpponentScore', '.page-header');
            global.slideModalMinMax('#TeamOpponentScore', '.page-header');


        };

        $scope.calculateSavePercentage = function () {

            if ($scope.GameStatistic.OpponentShotsOnGoal === undefined && $scope.GameStatistic.OpponentShotsOnGoal === null) {
                $scope.GameStatistic.SavePercentage = 0;
                return;
            }
            if ($scope.GameStatistic.GoalSaves === undefined && $scope.GameStatistic.GoalSaves === null) {
                $scope.GameStatistic.SavePercentage = 0;
                return;
            }
                        
            $scope.GameStatistic.OpponentShotsOnGoal = parseInt($scope.GameStatistic.OpponentShotsOnGoal);
            $scope.GameStatistic.GoalSaves = parseInt($scope.GameStatistic.GoalSaves);
            
            $scope.GameStatistic.SavePercentage = Math.round(($scope.GameStatistic.GoalSaves / $scope.GameStatistic.OpponentShotsOnGoal) * 1000) / 10;

        }

        global.sliderResize();

    }]);


})(angular.module('AdminCoachModuleSPA'));