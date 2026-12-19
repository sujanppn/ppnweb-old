
(function (module) {


    module.controller('PerformanceCenterCtrl', ['$scope', 'API', '$window', '$timeout', 'alertService', 'dialogService', 'localStorageService', '$location',
        function ($scope, API, $window, $timeout, alertService, dialogService, localStorageService, $location) {

            $window.document.title = "Performance Center";

            var isMobNTab = global.isTabOrMobile;
            $scope.isTabNMob = false;
            if (isMobNTab) {
                $scope.isTabNMob = true;
            }
            if (localStorage._UserType === 'Coach') {
                $scope.isCoach = true;
            }
            var d = new Date();
            var retriveDateFormate = (d.getMonth() + 1) + "/" + d.getDate() + "/" + d.getFullYear();
            var Today = moment(retriveDateFormate).format("MM/DD/YYYY");

            $scope._availableModel = {
                AvailableDate: Today
            };

            $scope._newNote = {
                StartDate: Today,
                EndDate: Today,
                AvailabilityId: '',
                Note: ''
            };
            $scope._statusText = '';
            $scope.mode = '';
            $scope.LstOfSeasionlistName = [];
            //var _orgId = 0;
            var showStatus = false;
            $scope.isProgramExecuteEnabled = false;

            var _orgId = 0;
            if (localStorage._OrgId && localStorage._OrgId !== '0') {
                _orgId = localStorage._OrgId;
                //$scope.isOrgValid = true;
            }
            var _orgSeasonId = 0;
            if (localStorage._OrgSeasonId && localStorage._OrgSeasonId !== '0') {
                _orgSeasonId = localStorage._OrgSeasonId;
            }

            var _username = $("#_user").val();
            $scope._userInfo = {};

            //Check org sports
            $scope._sportsName = '';
            var _sportsID = "";
            if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                $scope._sportsName = localStorage._OrgSportsName;
                _sportsID = parseInt(localStorage._OrgSportsId);
            }
            var isOrgAdmin = localStorageService.isOrgAdmin(_orgId);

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

            var dummyUserImage = baseURL + '/Content/images/dummy-profile-img.png';
            $scope.GameStatFieldList = [];
            $scope.userCity = '';
            //Location $scopes used in schedular dropdown
            $scope.location = {};
            $scope.location.ItemLocations = [];
            //end Location $scope
            $scope.availableDateSet = moment(new Date()).format("MM/DD/YYYY");

            $scope.circleObj = {};
            var getUserInfo = function () {

                API.get("/CoachProfile/GetCoachPublicProfile/" + _orgId + '/' + _orgSeasonId, { ShowLoader: true }).then(function (results) {

                    var data = results.data;
                    if (data != null && data != undefined) {
                        $scope.userCity = data.City;
                        if (data.StateName) {
                            $scope.userCity += "," + data.StateName;
                        }
                        if (data.UserProfileImage !== "") {
                            $scope.imgSrc = data.UserProfileImage;
                        }
                        else {
                            $scope.imgSrc = dummyUserImage;
                        }

                        $scope._userInfo = data;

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

                        if ($scope._userInfo.SeasonTeamNames) {
                            var arrayOfSeasonTeamNames = $scope._userInfo.SeasonTeamNames.split(',');
                            $scope.LstOfSeasionlistName = arrayOfSeasonTeamNames;
                        }

                        setTimeout(function () {
                            $("#profile-user-photo").attr("src", localStorage._ProfileImage + global.getMillisecondQueryString());
                        }, 0);
                        StatusSwitch();

                        getCurrentOrgLocation();
                    }

                });
            }
            getUserInfo();

            $scope.callGetUserInfo = function () {
                getUserInfo();
            };
            function StatusSwitch() {
                if ($scope._userInfo.UserUnavailable == null || $scope._userInfo.UserUnavailable.AvailState == '' || $scope._userInfo.UserUnavailable.AvailState == "Available") {
                    $scope.ReturnEndDate = '';
                    $scope._userInfo.AvailableState = '';
                    $scope.mode = "Available";
                    if ($scope._userInfo.UserUnavailable != null && $scope._userInfo.UserUnavailable.AvailState != '') {
                        $scope.mode = $scope._userInfo.UserUnavailable.AvailState;
                    }
                    $("#note-div").hide();
                    $("#statusname").html();
                }
                else {
                    $scope._userInfo.AvailableState = '';
                    if ($scope._userInfo.UserUnavailable.AvailStateLookupName == 'injured') {
                        $scope._userInfo.AvailableState = "(" + $scope._userInfo.UserUnavailable.InjuryStatusName + " ," + $scope._userInfo.UserUnavailable.InjuryTypeName + ")";
                    }
                    var rDate = $scope._userInfo.UserUnavailable.ToDate;
                    $scope._userInfo.UnAvailabilityNote = $scope._userInfo.UserUnavailable.Remarks;
                    var omitTime = moment.utc(rDate).format('MM/DD/YYYY');
                    $scope.ReturnEndDate = "Expected Return Date : " + omitTime;
                    $scope.mode = $scope._userInfo.UserUnavailable.AvailState;
                    $("#note-div").show();
                }
            }

            $scope.AvailableChange = function () {
                $scope.$broadcast('sliderOpenChangeAvailableStatus', $scope._userInfo.UserUnavailable);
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

            if (_orgSeasonId && _orgSeasonId !== '0') {
                getOrgTeamStats();
            }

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

                if (_orgSeasonId && _orgSeasonId !== '0') {
                    $scope.SelectedTeamName = teamName;
                    OrganizationBaseballStatGameWise(seasonTeamId);
                }
            };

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


            $scope.ChangeAvailableStatusCompExp = function () {
                global.slideModalMinMax('#ChangeAvailableStatus', '.page-header', 'S');

            };

            $scope.ChangeAvailableStatusCloseBtn = function () {
                global.slideModalShow('#ChangeAvailableStatus', '.page-header', 'S');
                $('#ChangeAvailableStatus.popupSlide').removeAttr('size');
            };

            //End of Change Available Status

            $scope.leaderboardLookupEditSliderClose = function () {

                //$scope._activityLookup = [];
                //$scope.tempLeaderboardTabs = [];
                //$scope._leaderboardTabs = [];
                //$scope._leaderboardData = [];
                //getActivityLookup(true);
             

                global.slideModalShow('#leaderboardLookupEditSlider', '.page-header', 'S');
                $('#ChangeAvailableStatus.popupSlide').removeAttr('size');
            };


            // Program execute
            $scope.executeProgram = function (eventMetaId, programTemplateId) {
                if (programTemplateId) {
                    $scope.$broadcast('eventIdForProgramExecute', eventMetaId);
                }
                else {
                    alert("Program template is not linked with this event.");
                }
            };

            //Weather Implementation

            var getCurrentOrgLocation = function () {
                //$("#weatherId").css("display", "block");
                //var currentSelectedOrgModel;
                //var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];
                //if (localStorage._OrgId && localStorage._OrgId != '0') {
                //    if (roleList && roleList.length > 0) {
                //        currentSelectedOrgModel = global.getMatchedListByProperty(roleList, 'OrganizationId', _orgId);
                //    }
                //    $scope.organizationName = currentSelectedOrgModel[0].OrganizationName;

                //    if (currentSelectedOrgModel[0].City) {
                //        $.simpleWeather({
                //            zipcode: '',
                //            //    woeid: '2487956', //2357536
                //            location: currentSelectedOrgModel[0].City,
                //            unit: 'f',
                //            success: function (weather) {
                //                $scope.weather = weather;
                //                $scope.$apply();
                //            },
                //            error: function (error) {
                //                $("#weather1").html('<p>' + error + '</p>');
                //            }
                //        });
                //    }
                //}
                //else if ($scope.userCity) {

                //    $.simpleWeather({
                //        zipcode: '',
                //        //    woeid: '2487956', //2357536
                //        location: $scope.userCity,
                //        unit: 'f',
                //        success: function (weather) {
                //            $scope.weather = weather;
                //            $scope.$apply();
                //        },
                //        error: function (error) {
                //            $("#weather1").html('<p>' + error + '</p>');
                //        }
                //    });

                //} else {

                //    $("#weatherId").css("display", "none");
                //}

            };


            $(window).resize(function () {
                if ($scope.isTabNMob) {
                    var myAgendaOffset = $('.main-content').offset().top;
                    var winHeight = $(window).height();
                    var reqHeight = winHeight - myAgendaOffset;
                    $('.km-pane-wrapper').css({ 'height': reqHeight });
                }
            });

            global.sliderResize();

            /*Show popup if email is not verified after login*/
            global.showEmailVerifyAlert();

            //Performance center stats
            $scope.defaultPic = baseURL + "/Content/assets/images/avatar_small.png";

            var getMatchedIndexByItemDetail = function (arr, itemId, IsActivityOrStat) {
                var index = -1;
                for (var i = 0; i < arr.length; i++) {
                    if (arr[i]["ItemId"] === itemId && arr[i]["IsActivityOrStat"] === IsActivityOrStat) {
                        index = i;
                        break;
                    }
                }
                return index;
            };

            var getMatchedSettingIdByItemDetail = function (arr, itemId, IsActivityOrStat) {
                var id = null;
                for (var i = 0; i < arr.length; i++) {
                    if (arr[i]["ItemId"] === itemId && arr[i]["IsActivityOrStat"] === IsActivityOrStat) {
                        id = arr[i]["OrgLeaderBoardSettingId"];
                        break;
                    }
                }
                return id;
            };

            $scope._pcStats = {
                ProgramCompliance: 0,
                SurveyCompliance: 0
            };
            var getPerformanceCenterStats = function () {
                API.get("/CoachProfile/GetCoachPerformanceCenterStats/" + _orgId + "/" + _orgSeasonId).then(function (data) {
                    $scope._pcStats = data.Data;
                });
            };

            getPerformanceCenterStats();

            $scope._activityLookup = [];
            var getActivityLookup = function (isClose) {
                var params = {
                    OrganizationId: _orgId,
                    PBActivityTypeId: 0,
                    Page: 1,
                    PageSize: 1,
                    SearchText: "",
                    ShowAll: true
                };
                var idx = -1;
                API.getWithParams("/ActivityBuilder/SearchInPb", params).then(function (data) {
                    $scope._activityLookup = data.Data.Activity;

                    $timeout(function () {
                        angular.forEach($scope._leaderboardTabs, function (o, k) {
                            if (o.IsActivityOrStat === "A") {
                                idx = global.getMatchedIndexByObject($scope._activityLookup, "PBActivityId", o.ItemId);
                                if (idx > -1) {
                                    $scope._activityLookup[idx].IsChecked = true;
                                }
                            }
                        });
                        if (isClose) {
                            getLeaderboardSetting(true);
                        }
                    }, 499);

                });
            };

            $scope._statsLookup = [];
            var getStatsLookup = function () {
                var idx = -1;
                API.get("/Organization/LeaderBoardGameStatLookupGet/" + _orgId + "/" + _sportsID).then(function (data) {
                    $scope._statsLookup = data.Data;

                    $timeout(function () {
                        angular.forEach($scope._leaderboardTabs, function (o, k) {
                            if (o.IsActivityOrStat === "S") {
                                idx = global.getMatchedIndexByObject($scope._statsLookup, "GameStatisticsId", o.ItemId);
                                //console.log(idx);
                                if (idx > -1) {
                                    $scope._statsLookup[idx].IsChecked = true;
                                }
                            }
                        });
                    }, 499);

                });
            };


            $scope.tempLeaderboardTabs = [];
            $scope._leaderboardTabs = [];
            $scope._leaderboardData = [];
            var getLeaderboardSetting = function (init) {
                $scope.tempLeaderboardTabs = [];
                API.getWithParams("/Organization/OrgLeaderBoardSettingGet", { OrganizationId: _orgId }).then(function (data) {
                    if (data.Data && data.Data.length) {
                        $scope._leaderboardTabs = angular.copy(data.Data, $scope._leaderboardTabs);
                        $scope.tempLeaderboardTabs = angular.copy(data.Data, $scope.tempLeaderboardTabs);

                        // get leaderboard data, select first or default tab
                        if (init) {
                            $scope.getLeaderboardData(data.Data[0]);
                        }
                    }
                    else {
                        $scope.tempLeaderboardTabs = [];
                        $scope._leaderboardTabs = [];
                    }
                });
            };
            getLeaderboardSetting(true);

            var saveLeaderboardSetting = function (setting) {
                var model = {
                    OrganizationId: _orgId,
                    IsActivityOrStat: setting.IsActivityOrStat,
                    GameStatisticsId: setting.IsActivityOrStat === "S" ? setting.ItemId : null,
                    PBActivityId: setting.IsActivityOrStat === "A" ? setting.ItemId : null
                };
                return API.post("/Organization/OrgLeaderBoardSettingUpdate", model);
            };

            $scope.leaderboardEditSliderOpen = function () {
                getStatsLookup();
                getActivityLookup();
                global.slideModalShow('#leaderboardLookupEditSlider', '.page-header', 'S');
            };

            var isValidLeaderboardSettingCount = function () {
                if ($scope.tempLeaderboardTabs.length > 9) {
                    return false;
                }
                else {
                    return true;
                }
            };

            var idxLeaderboardItem = -1;
            var leaderboardObj = {};
            $scope.onCheckLeaderBoardLookup = function (item) {
                if (item.IsChecked === undefined || item.IsChecked === null) {
                    return;
                }

                if (item.IsChecked) {
                    if (!isValidLeaderboardSettingCount()) {
                        item.IsChecked = false;
                        alertService.showDialog("Error", "Selecting more than 10 settings is not allowed.");
                        return;
                    }

                    leaderboardObj = {};

                    if (item.PBActivityId > 0) {
                        leaderboardObj = {
                            OrgLeaderBoardSettingId: 0,
                            ItemId: item.PBActivityId,
                            ItemName: item.ActivityName,
                            IsActivityOrStat: "A"
                        };
                    }
                    else if (item.GameStatisticsId > 0) {
                        leaderboardObj = {
                            OrgLeaderBoardSettingId: 0,
                            ItemId: item.GameStatisticsId,
                            ItemName: item.StatName,
                            IsActivityOrStat: "S"
                        };
                    }

                    saveLeaderboardSetting(leaderboardObj).then(function (data) {
                        $scope.tempLeaderboardTabs.push(leaderboardObj);
                        getLeaderboardSetting(true);
                    }, function (data) {
                        item.IsChecked = false;
                    });
                }
                else {

                    dialogService.showDialog("Confirmation", "Are you sure?").then(function (res) {
                        idxLeaderboardItem = -1;
                        if (item.PBActivityId > 0) {
                            idxLeaderboardItem = getMatchedIndexByItemDetail($scope.tempLeaderboardTabs, item.PBActivityId, "A");
                            item.OrgLeaderBoardSettingId = getMatchedSettingIdByItemDetail($scope._leaderboardTabs, item.PBActivityId, "A");
                        }
                        else if (item.GameStatisticsId > 0) {
                            idxLeaderboardItem = getMatchedIndexByItemDetail($scope.tempLeaderboardTabs, item.GameStatisticsId, "S");
                            item.OrgLeaderBoardSettingId = getMatchedSettingIdByItemDetail($scope._leaderboardTabs, item.GameStatisticsId, "S");
                        }

                        if (idxLeaderboardItem > -1) {
                            //delete setting
                            deleteLeaderboardSetting(item.OrgLeaderBoardSettingId).then(function (data) {
                                $scope.tempLeaderboardTabs.splice(idxLeaderboardItem, 1);
                                getLeaderboardSetting(true);
                            }, function (data) {
                                item.IsChecked = true;
                            });
                        }
                        else {
                            alertService.showDialog("Error", "Sorry, an error have occured. Please try again later.");
                        }
                    }, function (res) {
                        item.IsChecked = true;
                    });
                }
            };

            $scope.getLeaderboardData = function (setting) {
                var params = {
                    OrganizationId: _orgId,
                    ItemId: setting.ItemId,
                    IsActivityOrStat: setting.IsActivityOrStat,
                    SeasonId: _orgSeasonId,
                    OrgLeaderBoardSettingId: setting.OrgLeaderBoardSettingId
                    //ShowAll: 1
                };
                API.getWithParams("/Organization/OrgLeaderBoardGet", params).then(function (data) {
                    $scope._leaderboardData = data.Data.LeaderBoard;
                });
            };

            var deleteLeaderboardSetting = function (orgLeaderBoardSettingId) {
                return API.delete("/Organization/OrgLeaderBoardSettingDelete/" + orgLeaderBoardSettingId);
            };

            $scope.knobOptions = {
                readOnly: true,
                width: 70,
                height: 70,
                thickness: 0.1,
                fgColor: '#007AFF',
                //displayInput: true
                draw: function () {
                    $(this.i).val(this.cv + '%') //Puts a percent after values
                }
            };

            //Counts
            $scope.gotoRelatedPage = function (page) {
                if (page === "team") {
                    $location.url("/coachmyteams");
                }
                else if (page === "allplayers") {
                    if (isOrgAdmin) {
                        $location.url("/" + page);
                    }
                }
            };

            //External login
            $scope._connectedProviders = {
                Facebook: false,
                Google: false
            };
            var extProviders = localStorage._ExternalProviders;
            if (extProviders) {
                extProviders.split(",").forEach(function (value, index) {
                    if (value === "Facebook") {
                        $scope._connectedProviders.Facebook = true;
                    }
                    else if (value === "Google") {
                        $scope._connectedProviders.Google = true;
                    }
                });
            }

            $scope.externalLogin = function (provider) {
                var redirectUri = baseURL + '/authcomplete.html';

                var externalProviderUrl = apiURL + "/Account/ExternalLogin"
                    + "?provider=" + provider
                    + "&response_type=token"
                    + "&client_id=PPNAPP"
                    + "&redirect_uri=" + redirectUri
                    + "&connect_case=connect";

                window.$windowScope = $scope;

                var oauthWindow = window.open(externalProviderUrl, "Authenticate Account", "location=0,status=0,width=800,height=600");
            };

            $scope.authCompletedCB = function (fragment) {
                //update db
                $scope.$apply(function () {
                    var model = {
                        UserId: localStorage._UserId,
                        OAuthAccessToken: fragment.external_access_token,
                        ExternalIdentifier: fragment.external_identifier,
                        ProviderName: fragment.provider,
                        Email: fragment.external_email
                    };
                    var config = { DefaultSuccessMessage: "You are now connected with " + fragment.provider };
                    API.post("/Account/ConnectExternalLogin", JSON.stringify(model), config).then(function (data) {
                        //update UI
                        $scope._connectedProviders[fragment.provider] = true;
                    });
                });
            };

        }]);


})(angular.module('AdminCoachModuleSPA'));

