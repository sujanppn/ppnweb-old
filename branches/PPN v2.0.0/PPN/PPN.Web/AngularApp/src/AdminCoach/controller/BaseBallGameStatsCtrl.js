
(function (module) {


    module.controller('BaseBallGameStatsCtrl', ['$scope', 'API', 'dialogService', '$location', '$window', 'SchedulerService', '$rootScope', '$routeParams', '$timeout', 'AdminCoachForGameStatService', 'ServicesForScheduleDate',
    function ($scope, API, dialogService, $location, $window, SchedulerService, $rootScope, $routeParams, $timeout, AdminCoachForGameStatService, ServicesForScheduleDate) {

        var dummyUserPhoto = baseURL + '/Content/assets/images/ppn/user.jpg';
        var dummyTeamLogoURL = baseURL + '/Content/images/dummy-team-img.jpg';

        //Check org sports
        $scope._sportsName = '';
        if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
            $scope._sportsName = localStorage._OrgSportsName;
        }

        $scope.initialVal = 0;

        if ($scope.initialVal == 0) {

            ServicesForScheduleDate.setStartDate('');
        }

        $scope.isShowStatsPart = false;
        $scope.PlayerInfo = {};
        $scope.GameStatistic = {};
        $scope.UserProfileImageSelected = '';

        var chkfirst = 0;

        var SelectedSeasonTeamId = 0;
        var SelectedEventMetaId = 0;
        var _opponentTeamGameRosterId = 0;
        $scope._homeAwayLabel = "";
        var _opponentTeamId = 0;

        var CurrentBaseballPlayerStatId = 0;

        $scope.ArrivalTime = [];
        $scope.IsComment = false;

        //For EventUmpires
        $scope._availableUmpireListTemp = [];
        $scope._assignedUmpiredIds = [];
        var mapper = {
            Id: 'CoachId',
            Value: 'FullName'
        };
        var GetGameRosterTeamScore = function () {
            $scope.GameStat = {};
            API.get('/gamemanagement/GetGameRosterTeamScore/' + SelectedEventMetaId).then(function (data) {
                $scope.GameStat = data.Data;

                angular.copy($scope.GameStat.OrgUmpires, $scope._availableUmpireListTemp);
                angular.copy($scope.GameStat.AssignedEventUmpires, $scope._assignedUmpiredIds);


                //console.log($scope.GameStat);
                if ($scope.GameStat) {

                    if ($scope.GameStat.TeamImage) {
                        //$scope.GameStat.TeamImage = TeamImage;
                    } else {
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


        var getAvailableUmpireList = function () {
            $scope._availableUmpireList = [];

            angular.copy($scope._availableUmpireListTemp, $scope._availableUmpireList);

            if ($scope._availableUmpireList.length > 0) {
                var addeIsCheckedDataList = global.addItemIsCheckedAndReturnList($scope._availableUmpireList);
                $scope._availableUmpireList = global.comapreListWithMapperAndReturnList(addeIsCheckedDataList, $scope._assignedUmpiredIds, mapper);

            } else {
                $scope._availableUmpireList = global.addItemIsCheckedAndReturnList($scope._availableUmpireList);
            }
        };


        var GetGameRosterLineUpCardPlayer = function (eventMetaId) {
            $scope.GameRosterId = eventMetaId;
            if ($scope._homeAwayLabel == "away") {
                $scope.GameRosterId = _opponentTeamGameRosterId
            }
            $scope.LineUpPlayerList = [];
            $scope.PlayerInfo = {};
            $scope.GameStatistic = {};
            $scope.UserProfileImageSelected = '';
            //console.log("gs: " + $scope.GameRosterId + "label: " + $scope._homeAwayLabel);
            API.get('/organization/GetGameRosterLineUpCard/' + $scope.GameRosterId).then(function (data) {

                $scope.dummyUserPhotoD = dummyUserPhoto;
                if (data.Data != null && data.Data.length > 0) {
                    $scope.LineUpPlayerList = data.Data;
                    $scope.PlayerInfo.Pid = $scope.LineUpPlayerList[0].PlayerId;
                    $scope.PlayerInfo.PName = $scope.LineUpPlayerList[0].UserFullName;
                    $scope.PlayerInfo.PositionName = $scope.LineUpPlayerList[0].PositionName;
                    $scope.PlayerInfo.JerseyNumber = $scope.LineUpPlayerList[0].JerseyNumber;

                    if ($scope.LineUpPlayerList[0].UserProfileImage !== '' && $scope.LineUpPlayerList[0].UserProfileImage !== null) {
                        $scope.PlayerInfo.UserProfileImageSelected = $scope.LineUpPlayerList[0].UserProfileImage + '?v=' + Date.now();

                    } else {
                        $scope.PlayerInfo.UserProfileImageSelected = dummyUserPhoto + '?v=' + Date.now();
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
                    $scope.GameStatistic.Average = 0.0;
                    $scope.PlayerInfo.UserProfileImageSelected = '';
                }

            });

        };

        var init = function () {

            SelectedEventMetaId = 0;
            SelectedSeasonTeamId = 0;
            path = $location.search();
            // eventId/:gameTitle/:seasonTeamId         
            if (path.eventId && path.stId > 0 && path.title && path.eventId != 0) {
                $scope.initialVal = 1;
                if ($scope._sportsName == 'baseball' || $scope._sportsName == 'Baseball' || $scope._sportsName == 'softball' || $scope._sportsName == 'Softball') {
                    if (chkfirst == 0) {
                        //console.log("inside: " +JSON.stringify(path));
                        SelectedEventMetaId = path.eventId;
                        //OpponentTeamGameRosterId = path.OpponentTeamGameRosterId;
                        SelectedSeasonTeamId = path.stId;
                        GetGameRosterLineUpCardPlayer(path.eventId);
                        $scope.GameTitle = path.title;
                        GetGameRosterTeamScore();
                        chkfirst = 1;
                        //slideOn('#GameStat', '.page-header');
                    }
                } else {
                    // global.slideModalShow('#GameStat', '.page-header');
                    alert("We are working on it...");
                    return;
                }
            } else {

                if (path.stId == 0 || path.stId == "0") {
                    alert('Season team not set yet !');
                }

                $scope.chkfirst = 0;
                $scope.initialVal = 0;
                location.hash = /gamemanagement/;
                return;
            }

        }; init();

        //Start Player Game Stat(1st page)

        var statAvgCalculator = function (hits, atBat) {
            // atBat = total, hits = net hit
            var avg = '';
            if (!atBat) {
                return '.000';
            }
            if (!hits) {
                hits = 0;
            }
            try {
                avg = hits / atBat;
                if (avg === 0) {
                    return '.000';
                }
                else {

                    if (isInt(avg)) {
                        return avg + '.000';
                    } else {

                        avg = (Math.round(avg * 1000) / 1000).toString().substring(1, 5);
                        while (avg.length < 4) {
                            avg = avg + '0';
                        }

                        return avg;
                    }
                }
            } catch (e) {
                return '.000';
            }
        };

        function isInt(n) {
            return n % 1 === 0;
        };

        $rootScope.goToStatDialog = function (gameTitle, eventMetaId, rosterSeasonTeamId, data, homeAwayLabel, isHistoryTab) {

            var seasonTeamId = rosterSeasonTeamId;
           
            $scope._homeAwayLabel = homeAwayLabel;

            if ($scope._homeAwayLabel == 'away') {
                seasonTeamId = data.opponentTeamId;
                _opponentTeamId = data.opponentTeamId
                _opponentTeamGameRosterId = data.opponentTeamGameRosterId;

                if (isHistoryTab) {
                    seasonTeamId = data.OpponentTeamId;
                    _opponentTeamGameRosterId = data.OpponentTeamGameRosterId;
                    _opponentTeamId = data.OpponentTeamId

                }
            }

            //console.log(data);
            if (!eventMetaId)
            {
                eventMetaId = data.recurrenceId;
            }

            var dateForCalendar = ServicesForScheduleDate.getStartDate();

            if ($scope._sportsName == 'baseball' || $scope._sportsName == 'Baseball' || $scope._sportsName == 'softball' || $scope._sportsName == 'Softball') {
                $scope.initialVal = 1;
                var redirect = '/gamemanagement/' + '?eventId=' + eventMetaId + '&title=' + gameTitle + '&stId=' + seasonTeamId + '&cData=' + dateForCalendar;
                $location.url(redirect);

            } else {
                alert("We are working on it...");
                return;
            }

            // location.hash = redirect;
            //$timeout(function () {
            //    init();
            //}, 500);

            //  eventId/:gameTitle/:seasonTeamId
            //if ($scope._sportsName == 'baseball' || $scope._sportsName == 'Baseball') {
            //    if (chkfirst == 0) {
            //        SelectedEventMetaId = eventMetaId;
            //        SelectedSeasonTeamId = seasonTeamId;
            //        GetGameRosterLineUpCardPlayer(eventMetaId);
            //        $scope.GameTitle = gameTitle;
            //        GetGameRosterTeamScore();
            //        chkfirst = 1;
            //        //slideOn('#GameStat', '.page-header');
            //    }
            //} else {

            //    alert("We are working on it...");
            //    return;
            //}
        };

        window.onhashchange = function (e) {

            //   console.log(e.oldURL);
            //  console.log(e.originalEvent.newURL)        
            //   $scope.initialVal = 1;

            var oldUrl = e.oldURL;

            var str = window.location.href;
            var n = str.indexOf("eventId");
            var nvold = oldUrl.indexOf("gameroster");
            var cgameRoster = str.indexOf("gameroster");

            if (n != -1) {

                if (nvold == -1) {
                    init();
                }
            }
            else {
                //var isBackCase = 0;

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


        $scope.getPlayerData = function (playerName, playerId, playerImage, positionName, jerseyNumber, e) {

            $scope.PlayerInfo.PName = playerName;
            $scope.PlayerInfo.Pid = playerId;
            $scope.PlayerInfo.PositionName = positionName;
            $scope.PlayerInfo.JerseyNumber = jerseyNumber;

            if (playerImage !== '' && playerImage != null) {
                $scope.PlayerInfo.UserProfileImageSelected = playerImage + '?v=' + Date.now();;
            }
            else {
                $scope.PlayerInfo.UserProfileImageSelected = dummyUserPhoto + '?v=' + Date.now();
            }
            GetPlayerGameStatData();

            $('.pl-list').removeClass('active');
            $(e.target).closest('.pl-list').addClass('active');
        }

        $scope.SavePayerGameStat = function () {

            $scope.GameStatistic.PlayerId = $scope.PlayerInfo.Pid;

            $scope.GameStatistic.GameRosterId = SelectedEventMetaId;
            if ($scope._homeAwayLabel == "away") {
                $scope.GameStatistic.GameRosterId = _opponentTeamGameRosterId;
            }

            if ($scope._sportsName == "baseball") {
                $scope.GameStatistic.IsBaseball = true;
                $scope.GameStatistic.IsSoftball = false;

                if (CurrentBaseballPlayerStatId > 0) {
                    $scope.GameStatistic.BaseballPlayerStatId = CurrentBaseballPlayerStatId;
                } else {

                    $scope.GameStatistic.BaseballPlayerStatId = 0;
                }
            }

            if ($scope._sportsName == "softball") {
                $scope.GameStatistic.IsBaseball = false;
                $scope.GameStatistic.IsSoftball = true;

                console.log(CurrentBaseballPlayerStatId);

                if (CurrentBaseballPlayerStatId > 0) {
                    $scope.GameStatistic.SoftballPlayerStatId = CurrentBaseballPlayerStatId;
                } else {

                    $scope.GameStatistic.SoftballPlayerStatId = 0;
                }
            }

            //if (CurrentBaseballPlayerStatId > 0) {
            //    $scope.GameStatistic.BaseballPlayerStatId = CurrentBaseballPlayerStatId;
            //} else {

            //    $scope.GameStatistic.BaseballPlayerStatId = 0;
            //}


            console.log(JSON.stringify($scope.GameStatistic));
            API.post('/gamemanagement/UpdatePlayerGameStat', $scope.GameStatistic).then(function (data) {


            });
        };


        var GetPlayerGameStatData = function () {

            $scope.GameRosterIdForPlayerData = SelectedEventMetaId;
            if ($scope._homeAwayLabel == "away") {
                $scope.GameRosterIdForPlayerData = _opponentTeamGameRosterId;
            }


            var _isBaseballSports = false;
            var _isSoftballSports = false;

            _isBaseballSports = ($scope._sportsName == 'baseball') ? true : false;
            _isSoftballSports = ($scope._sportsName == 'softball') ? true : false;

           // alert(_isBaseballSports + "/" + _isSoftballSports);

            
            API.get('/gamemanagement/GetPlayerGameStat/' + $scope.GameRosterIdForPlayerData + '/' + $scope.PlayerInfo.Pid + '/' + _isBaseballSports + '/' + _isSoftballSports).then(function (data) {
                $scope.GameStatistic = {};
                if (data.Data != null) {
                    $scope.GameStatistic = data.Data;

                    if ($scope.GameStatistic.Average == '' || $scope.GameStatistic.Average == null || $scope.GameStatistic.Average == 0) {
                        $scope.GameStatistic.Average = 0.0;
                    }
                    if ($scope._sportsName == "baseball") {
                        CurrentBaseballPlayerStatId = data.Data.BaseballPlayerStatId;
                    }
                    if ($scope._sportsName == "softball") {
                        CurrentBaseballPlayerStatId = data.Data.SoftballPlayerStatId;
                    }
                    //CurrentBaseballPlayerStatId = data.Data.BaseballPlayerStatId;
                    if ($scope.GameStatistic.Comments != '' && $scope.GameStatistic.Comments != null) {
                        $scope.IsComment = true;
                    }
                }
                else {
                    CurrentBaseballPlayerStatId = 0;
                    $scope.GameStatistic = {};
                    $scope.GameStatistic.Average = 0.0;
                    $scope.IsComment = false;
                }
            });

        };


        $rootScope.GameStatCloseBtn = function () {
            chkfirst = 0;
            //slideOn('#GameStat', '.page-header');
            //global.slideModalShow('#GameStat', '.page-header');
            //$('#GameStat.popupSlide').removeAttr('size');

            location.hash = /gamemanagement/;
            $scope.PlayerInfo = {};

        };

        $rootScope.GameStatCompExp = function () {
            //slideExpand('#GameStat', '.page-header');
            global.slideModalMinMax('#GameStat', '.page-header');

        };

        // gameroster?eid=2217&sid=10
        $scope.changeLineUp = function () {
            var GameRosterIdForLineup = SelectedEventMetaId;
            var _selectedSeasonTeamId = SelectedSeasonTeamId

            var homeAwayLabel = $scope._homeAwayLabel;

            if ($scope._homeAwayLabel == "away") {
                GameRosterIdForLineup = _opponentTeamGameRosterId;
                _selectedSeasonTeamId = _opponentTeamId;
            }
            
            //var redirect = '/gameroster?eid=' + SelectedEventMetaId + '&sid=' + SelectedSeasonTeamId;
            var redirect = '/gameroster?eid=' + GameRosterIdForLineup + '&sid=' + _selectedSeasonTeamId + "&teamType=" + homeAwayLabel;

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
            getAvailableUmpireList();
            getGameTypeLookup();
            //  GerOrgTeamLookup();
            getArrivalTimeLookup();

            //slideOn('#TeamOpponentScore', '.page-header');
            global.slideModalShow('#TeamOpponentScore', '.page-header', 'M');

        };

        var getGameTypeLookup = function () {
            API.get('/CommonLookup/GetGeneralLookupJSON/' + "GameType", { ShowLoader: true }).then(function (data) {

                $scope.GameType = data.GAMETYPE;
                $scope.GameStat.GameTypeId = $scope.GameType[0].Id;
            });
        };

        var getArrivalTimeLookup = function () {
            API.get('/CommonLookup/GetGeneralLookupJSON/' + "ArrivalTime").then(function (data) {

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
            //  $scope.GameStat.IsHomeGame = $scope.IsHomeModel;     
            $scope.GameStat.AssignedEventUmpires = global.getListWithIdsByCheckIsCheckedTrue($scope._availableUmpireList, mapper) || [];

            API.post('/gamemanagement/GameRosterTeamScoreUpdate', JSON.stringify($scope.GameStat)).then(function (data) {
                global.slideModalShow('#TeamOpponentScore', '.page-header', 'M');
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

        //$scope.getNextPlayer = function (playerId) {

        //    var index = getIndexOf($scope.LineUpPlayerList, playerId, "PlayerId");
        //    var nextModel = $scope.LineUpPlayerList[index + 1];
        //    $scope.PlayerInfo.Pid = nextModel.PlayerId;
        //    $scope.PlayerInfo.PName = nextModel.UserFullName;
        //    if (nextModel.UserProfileImage !== '' && nextModel.UserProfileImage !== null) {
        //        $scope.UserProfileImageSelected = nextModel.UserProfileImage;

        //    } else {
        //        $scope.UserProfileImageSelected = dummyUserPhoto;
        //    }

        //};

        //$scope.getPrevPlayer = function (playerId) {
        //    var index = getIndexOf($scope.LineUpPlayerList, playerId, "PlayerId");
        //    var nextModel = $scope.LineUpPlayerList[index - 1];
        //    $scope.PlayerInfo.Pid = nextModel.PlayerId;
        //    $scope.PlayerInfo.PName = nextModel.UserFullName;
        //    if (nextModel.UserProfileImage !== '' && nextModel.UserProfileImage !== null) {
        //        $scope.UserProfileImageSelected = nextModel.UserProfileImage;

        //    } else {
        //        $scope.UserProfileImageSelected = dummyUserPhoto;
        //    }
        //};

        $rootScope.TeamOpponentScoreCloseBtn = function () {
            //slideOn('#TeamOpponentScore', '.page-header');

            global.slideModalShow('#TeamOpponentScore', '.page-header', 'M');
            $('#TeamOpponentScore.popupSlide').removeAttr('size');


        };

        $rootScope.TeamOpponentScoreCompExp = function () {

            //slideExpand('#TeamOpponentScore', '.page-header');
            global.slideModalMinMax('#TeamOpponentScore', '.page-header');


        };

        $scope.ChangeStatisticHitting = function (AtBat, BatHits, QABs) {

            //var result = BatHits / AtBat;
            //$scope.GameStatistic.Average = result.toFixed(3);

            if (typeof AtBat == 'undefined' || AtBat == null || AtBat == '') {
                AtBat = 0;
            }
            if (typeof BatHits == 'undefined' || BatHits == null || BatHits == '') {
                BatHits = 0;
            }
            if (typeof QABs == 'undefined' || QABs == null || QABs == '') {
                QABs = 0;
            }

            AtBat = global.convertToInt(AtBat);
            BatHits = global.convertToInt(BatHits);
            QABs = global.convertToInt(QABs);

            if (BatHits > AtBat && QABs > AtBat) {
                alert('BatHits and QABs is must be less then AtBat !');
                $scope.GameStatistic.BatHits = 0;
                $scope.GameStatistic.QABs = 0;
                $scope.GameStatistic.Average = '.000';
            }

            else if (BatHits > AtBat && QABs <= AtBat) {
                alert('BatHits must be less then AtBat !');
                $scope.GameStatistic.BatHits = 0;
                $scope.GameStatistic.Average = '.000';
            }

            else if (QABs > AtBat && BatHits <= AtBat) {
                alert('QABs must be less then AtBat !');
                $scope.GameStatistic.QABs = 0;
                $scope.GameStatistic.Average = '.000';
            }
            else {
                $scope.GameStatistic.Average = statAvgCalculator(BatHits, AtBat);
            }

        };


        $scope.ChangeStatisticPitching = function (pitchCount, pitchHits, bB, k) {

            if (typeof pitchCount == 'undefined' || pitchCount == null || pitchCount == '') {
                pitchCount = 0;
            }
            if (typeof pitchHits == 'undefined' || pitchHits == null || pitchHits == '') {
                pitchHits = 0;
            }
            if (typeof bB == 'undefined' || bB == null || bB == '') {
                bB = 0;
            }
            if (typeof k == 'undefined' || k == null || k == '') {
                k = 0;
            }

            pitchCount = global.convertToInt(pitchCount);
            pitchHits = global.convertToInt(pitchHits);
            bB = global.convertToInt(bB);
            k = global.convertToInt(k);

            if (pitchHits > pitchCount && bB > pitchCount && k > pitchCount) {
                alert('PitchHits,BB and K is must be less then PitchCount !');
                $scope.GameStatistic.PitchHits = 0;
                $scope.GameStatistic.BB = 0;
                $scope.GameStatistic.K = 0;
            }
            if (pitchHits > pitchCount && bB <= pitchCount && k <= pitchCount) {
                alert('PitchHits must be less then PitchCount !');
                $scope.GameStatistic.PitchHits = 0;
            }



            if ((parseInt(bB) > parseInt(pitchCount)) && (pitchHits <= pitchCount) && (k <= pitchCount)) {
                //  var currenttime = new Date() + 'BB must be less then PitchCount !' + pitchCount + "bB=" + bB;
                alert('BB must be less then PitchCount !');
                $scope.GameStatistic.BB = 0;
            }



            if (k > pitchCount && pitchHits <= pitchCount && bB <= pitchCount) {
                alert('K must be less then PitchCount !');
                $scope.GameStatistic.K = 0;
            }


        };

        global.sliderResize();

    }]);


})(angular.module('AdminCoachModuleSPA'));