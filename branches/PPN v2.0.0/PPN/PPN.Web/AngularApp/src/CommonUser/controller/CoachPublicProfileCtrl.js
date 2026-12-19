(function (module) {

    module.controller('CoachPublicProfileCtrl', ['$scope', 'API', 'blockUI', '$timeout', '$window', '$location', '$rootScope', function ($scope, API, blockUI, $timeout, $window, $location, $rootScope) {
        
        // var UserId = 0;
        var _orgId = 0;
        var _orgSeasonId = 0;

        var dummyUserImage = baseURL + '/Content/images/dummy-profile-img.png';

        if (localStorage._OrgId > 0 && localStorage._OrgId != undefined) {
            _orgId = localStorage._OrgId;
        }
        if (localStorage._OrgSeasonId > 0 && localStorage._OrgSeasonId != undefined) {
            _orgSeasonId = localStorage._OrgSeasonId;
        }

        $scope._userType = "";
        if (localStorage._UserType) {
            $scope._userType = localStorage._UserType.toLowerCase();
        }

        //Check org sports
        $scope._sportsName = '';
        if (localStorage._UserType == 'Coach') {
            if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                _sportsID = parseInt(localStorage._OrgSportsId);
                $scope._sportsName = localStorage._OrgSportsName;
            }
        }
        else if (localStorage._UserType == 'Player') {
            if (localStorage._SelectedSportsId && localStorage._SelectedSportsId !== '0') {
                _sportsID = localStorage._SelectedSportsId;
                $scope._sportsName = localStorage._SelectedSportsName.toLowerCase();
            }
        }

        var teamStatsUrl = "", gameStatsUrl = "", playerStatsUrl = "";
        var setStatsUrl = function () {
            if ($scope._sportsName === 'baseball') {
                teamStatsUrl = "/gamemanagement/OrganizationBaseballTeamStat/";
                gameStatsUrl = "/gamemanagement/OrganizationBaseballStatGameWise/";
                playerStatsUrl = "/gamemanagement/GamePlayerBaseballStatGet/";
            }
            else if ($scope._sportsName === 'soccer') {
                teamStatsUrl = "/gamemanagement/OrganizationSoccerTeamStat/";
                gameStatsUrl = "/gamemanagement/OrganizationSoccerStatGameWise/";
                playerStatsUrl = "/gamemanagement/GetRosterSoccerStats/";
            }
            else {
                teamStatsUrl = "";
                gameStatsUrl = "";
                playerStatsUrl = "";
            }
        };
        setStatsUrl();

        var getUserInfo = function (userId) {
            API.get("/Profile/GetCoachPublicProfile/" + userId + "/" + _orgId, { ShowLoader: true }).then(function (data) {               
                setUserInfoCoach(data);
                if ($scope._userType === 'coach') {
                    //getOrgTeamStats();
                }
            });
        };
        var setUserInfoCoach = function (coachData) {
            var data = coachData;
            if (data != null && data != undefined) {

                if (data.UserProfileImage !== "") {
                    $scope.imgSrc = data.UserProfileImage;
                }
                else {
                    $scope.imgSrc = dummyUserImage;
                }

                $scope._userInfo = data;

                if (data['HeightFeet'] != null && data['HeightFeet'] != 0) {
                    data['HeightFeet'] = data['HeightFeet'] + "' " + data['HeightInch'] + '"';
                }
                else {
                    data['HeightFeet'] = '';
                };

                // StatusSwitch();
                if ($scope._userInfo.Age != 0 && $scope._userInfo.Age != null) {
                    $scope._userInfo.Age = "[" + "Age" + " " + $scope._userInfo.Age + "]";
                }
                else {
                    $scope._userInfo.Age = '';
                };

                $scope._userInfo.DateOfBirth = moment($scope._userInfo.BirthDate).format('MMM DD ,YYYY');
                if (data.UserAbsence != null) {
                    $scope._newNote = data.UserAbsence;
                }

            }
        }
        $rootScope.getCoachPublicProfile = function (userId, orgId) {
            _orgId = (orgId && orgId !== '0') ? orgId : _orgId;
            var commonBlock = blockUI.instances.get('commonBlockUI');
            commonBlock.start('Requesting..');
            getUserInfo(userId);
            global.slideModalShow('#CoachPublicProfile', '.page-header');
            $timeout(function () {
                commonBlock.stop();
            }, 1000);
        };

        //popupSlideClose and 

        $scope.CoachPublicProfileCloseBtn = function () {
            //slideOn('#performanceCenter', '.page-header');
            global.slideModalShow('#CoachPublicProfile', '.page-header');

        };

        $scope.CoachPublicProfileCompExp = function () {
            //slideExpand('#performanceCenter', '.page-header');
            global.slideModalMinMax('#CoachPublicProfile', '.page-header');

        };


        //Organization Game Stats

        var getOrgTeamStats = function () {
            if (!teamStatsUrl) {
                return;
            }
            API.get(teamStatsUrl + _orgSeasonId).then(function (data) {
                if (data != null && data.Data) {
                    $scope.GameStatFieldList = data.Data;
                }
            });
        };

        var OrganizationBaseballStatGameWise = function (seasonTeamId) {
            if (!gameStatsUrl) {
                return;
            }

            API.get(gameStatsUrl + seasonTeamId).then(function (data) {
                if (data != null && data.Data) {
                    $scope.GameStatOrgGameWiseList = data.Data;
                }
                global.slideModalShow('#OrgGameStat', '.page-header', 'L');
            });

        };

        var GamePlayerBaseballStat = function (gameRosterId) {
            if (!playerStatsUrl) {
                return;
            }

            API.get(playerStatsUrl + gameRosterId, { ShowLoader: true }).then(function (data) {
                if (data != null && data.Data) {
                    $scope.GameStatOrgGamePlayerListTest = data.Data;
                    global.slideModalShow('#OrgGameStatPlayerLst', '.page-header', 'L');
                }
            });
        };

        $scope.GetAllPlayerListWithStatsData = function (gameRosterId, gameEventName) {
            $scope.SelectedGameName = gameEventName;
            GamePlayerBaseballStat(gameRosterId);
        };

        $scope.OrganizationBaseballStatGameWise = function (seasonTeamId, teamName) {
            $scope.SelectedTeamName = teamName;
            OrganizationBaseballStatGameWise(seasonTeamId);
        }

        $scope.OrgGameStatPlayerLstCloseBtn = function () {
            //slideOn('#performanceCenter', '.page-header');
            global.slideModalShow('#OrgGameStatPlayerLst', '.page-header', 'L');
            $('#OrgGameStatPlayerLst.popupSlide').removeAttr('size');

        };

        $scope.OrgGameStatPlayerLstCompExp = function () {
            //slideOn('#performanceCenter', '.page-header');
            global.slideModalMinMax('#OrgGameStatPlayerLst', '.page-header');
        };

        $scope.OrgGameStatCloseBtn = function () {
            global.slideModalShow('#OrgGameStat', '.page-header', 'L');
            $('#OrgGameStat.popupSlide').removeAttr('size');
        };

        $scope.OrgGameStatCompExp = function () {
            global.slideModalMinMax('#OrgGameStat', '.page-header');
        };

        //End Organization Game Stats

        var expandState = false;

        $(window).resize(function () {
            var winHeight = $(window).height(),
                winWidth = $(window).width(),
                size = $('.popSlide').attr('size'),
                slideWidth;

            if (size == 'L') {
                slideWidth = '95%';
            } else if (size == 'M') {
                slideWidth = '75%';
            } else {
                slideWidth = '50%';
            }

            $('.popupSlide').each(function (elem) {
                if ($(this).find('.expandcompress i.fa').hasClass('fa-expand')) {
                    $(this).css({ 'width': slideWidth, 'height': winHeight });
                    $(this).find('.popupSlideBody').css({ 'height': winHeight, 'width': 100 + '%' });
                } else {
                    $(this).css({ 'width': winWidth, 'height': winHeight });
                    $(this).find('.popupSlideBody').css({ 'width': winWidth, 'height': winHeight });
                }
            });
        });



    }]);

})(angular.module('CoachPublicProfileModule', []));