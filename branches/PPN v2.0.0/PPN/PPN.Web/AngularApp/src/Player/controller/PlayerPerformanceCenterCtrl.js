
(function () {
    angular.module('PlayerModuleSPA').controller('PlayerPerformanceCenterCtrl', ['$scope', 'API', '$window', '$upload', 'blockUI', '$timeout', 'inform', '$compile', 'localStorageService',
        '$location','$http',
        function ($scope, API, $window, $upload, blockUI, $timeout, inform, $compile, localStorageService, $location, $http) {
            $window.document.title = "Performance Center";
            var isMobNTab = global.isTabOrMobile;
            $scope.isTabNMob = false;
            if (isMobNTab) {
                $scope.isTabNMob = true;
            }
            var _sportsID = 0;
            $scope._sportsName = '';
            if (localStorage._SelectedSportsId && localStorage._SelectedSportsId !== '0') {
                _sportsID = localStorage._SelectedSportsId;
                $scope._sportsName = localStorage._SelectedSportsName.toLowerCase();
            }
            $scope.isVideoNotFound = false;
            var d = new Date();
            var retriveDateFormate = (d.getMonth() + 1) + "/" + d.getDate() + "/" + d.getFullYear();
            var Today = moment(retriveDateFormate).format("MM/DD/YYYY");
            $scope._availableModel = {
                AvailableDate: Today
            };
            $scope._statusText = '';
            $scope.mode = '';
            $scope._userType = '';
            $scope.userCity = '';
            var _username = $("#_user").val();
            $scope._userInfo = {};
            var dummyUserImage = baseURL + '/Content/images/dummy-profile-img.png';
            $scope.isProgramExecuteEnabled = false;
            $scope.weatherCustom = {};

            var downloadBlockUI = blockUI.instances.get('downloadBlockUI');

            $scope.PerDocument = {
                UserDocId: '0',
                DocTypeId: '',
                DocSharedOrgs: [],
                DocumentPath: '',
                DocName: [],
                UserId: 0,
                PreviousDocTypeId: 0,
                ShareWithRecCoach:false
            };
            var _userId = 0;

            if (localStorage._UserId) {
                _userId = localStorage._UserId;
            }


            // if parent 
            if (localStorage._UserType) {
                $scope._userType = localStorage._UserType;
            }
            var _selectedChildUserId = 0;
            var _isParent = false;
            if ($scope._userType === "Parent") {
                _isParent = true;
                _selectedChildUserId = localStorageService.getSelectdChildUserId();
            }


            //Video filter by year and month
            $scope.listOfYear = [];
            var date = new Date();
            var currentYear = date.getFullYear();
            var currentMonth = date.getMonth() + 1;
            var createYears = function () {
                var startYear = 2016;
                for (var i = startYear; i <= (currentYear + 1); i++) {
                    $scope.listOfYear.push({
                        "Value": i,
                        "DisplayValue": i
                    });
                }
            }; createYears();

            $scope.month = '';
            $scope.year = '';
           // $scope.month = currentMonth;
           // $scope.year = currentYear;


            $scope._newNote = {
                StartDate: Today,
                EndDate: Today,
                AvailabilityId: '',
                Note: '',
                InjuryTypeId: '',
                InjuryStatusId: '',
                IsShowInjury: false,
                InjuryTypeLookupList: [],
                InjuryStatusLookupList: [],
                SportsId: _sportsID
            };
            var teamStatsForPlayerUrl = "", gameStatsForPlayerUrl = "";
            var setStatsUrl = function () {
                if ($scope._sportsName === 'baseball') {
                    teamStatsForPlayerUrl = "/gamemanagement/PlayerProfileBaseballStatByTeam/";
                    gameStatsForPlayerUrl = "/gamemanagement/PlayerProfileBaseballStat/";
                }
                else if ($scope._sportsName === 'soccer') {
                    teamStatsForPlayerUrl = "/gamemanagement/PlayerProfileSoccerStatByTeam/";
                    gameStatsForPlayerUrl = "/gamemanagement/PlayerProfileSoccerStat/";
                }
                else {
                    teamStatsForPlayerUrl = "";
                    gameStatsForPlayerUrl = "";
                }
            };
            setStatsUrl();
            $scope.EvaluationResultlist = [];
            var getUserInfo = function () {
                // API.get("/Profile/GetPublicProfile?sportsId=" + _sportsID+'&userTimezone=' + global.userTimezoneOffset).then(function (data) {

                var url = "";
                url = "/Profile/PlayerPublicProfile?sportsId=" + _sportsID + '&userTimezone=' + global.userTimezoneOffset;
                if (_isParent) {
                    url = "/Profile/PlayerPublicProfile?sportsId=" + _sportsID + '&userTimezone=' + global.userTimezoneOffset + '&UserId=' + _selectedChildUserId;
                }
                API.get(url).then(function (data) {
                    data = data.Data;
                    if (data != null && data != undefined) {
                        $scope.userCity = data.City;
                        if (data.UserProfileImage !== "") {
                            $scope.UserProfileImage = data.UserProfileImage;
                        } else {
                            $scope.UserProfileImage = dummyUserImage;
                        }
                        $scope._userInfo = data;
                        $scope._userInfo.DateOfBirth = moment($scope._userInfo.BirthDate).format('MMM DD , YYYY');

                        if ($scope._userInfo.Age != 0 && $scope._userInfo.Age != null) {
                            $scope._userInfo.Age = $scope._userInfo.Age;
                        }
                        else {
                            $scope._userInfo.Age = '';
                        };
                        if (localStorage._UserType !== 'Parent') {
                            setTimeout(function () {
                                $("#playerProfileImageId").attr("src", localStorage._ProfileImage + global.getMillisecondQueryString());
                            }, 0);
                        }
                        StatusSwitch();
                        getOrgidff();
                    }
                });
            }
            getUserInfo();

            $scope.callgetUserInfoFun = function () {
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
                        $scope._userInfo.AvailableState = "( " + $scope._userInfo.UserUnavailable.InjuryStatusName + " ," + $scope._userInfo.UserUnavailable.InjuryTypeName + " )";
                    }
                    var rDate = $scope._userInfo.UserUnavailable.ToDate;
                    $scope._userInfo.UnAvailabilityNote = $scope._userInfo.UserUnavailable.Remarks;
                    var omitTime = moment.utc(rDate).format('MM/DD/YYYY');
                    $scope.ReturnEndDate = "Expected Return Date : " + omitTime;
                    $scope.mode = $scope._userInfo.UserUnavailable.AvailState;
                    $("#note-div").show();
                }
            }
            //Player Change Aviable

            $scope.AvailableChange = function () {
                $scope.$broadcast('playerOpenChangeAvailableStatusSlider', $scope._userInfo.UserUnavailable)
            };

            //End Player Change Aviable Status

            //Player evaluation section
            $scope.evaluationResult = {};
            $scope.knobOptions = {
                readOnly: true,
                width: 45,
                height: 45,
                thickness: .1,
                //  fgColor: "#fffb00",
                displayInput: false
            }
            $scope._activityDetail = { TotalScore: 0, AverageScore: 0 };
            $scope.evalGroupActivities = [];
            var setActivityGroupwise = function () {
                $scope.evalGroupActivities = [];
                angular.forEach($scope._activityDetail.EvaluationGroups, function (obj) {
                    var list = global.getMatchedListByProperty($scope._activityDetail.Activities, 'EvaluationGroup', obj.Value);
                    $scope.evalGroupActivities.push(list);
                });
                global.slideModalShow('#performanceCenter', '.page-header', 'S');
            }
            $scope.getActivityDetailByTab = function (actGroupId) {
                API.get('/Scheduler/GetPlayerEvaluationInfo/' + $scope.EvaluationResult.TryoutId + '/' + actGroupId, { ShowLoader: true }).then(function (data) {
                    if (!isNaN(data.Data['TotalScore'])) {
                        data.Data['TotalScore'] = Math.round(data.Data['TotalScore'] * 100) / 100;
                    }

                    if (!isNaN(data['AverageScore'])) {
                        data.Data['AverageScore'] = Math.round(data.Data['AverageScore'] * 100) / 100;
                    }
                    $scope._activityDetail = data.Data;
                    if ($scope._activityDetail.EvaluationGroups.length > 0) {
                        setActivityGroupwise();
                    }
                    else {
                        $('#activityModal').modal('show');
                    }
                });
            }
            $scope.getActivityDetailByTabAllEvaluation = function (tryoutId, actGroupId) {
                API.get('/Scheduler/GetPlayerEvaluationInfo/' + tryoutId + '/' + actGroupId).then(function (data) {
                    if (!isNaN(data.Data['TotalScore'])) {
                        data.Data['TotalScore'] = Math.round(data.Data['TotalScore'] * 100) / 100;
                    }
                    if (!isNaN(data.Data['AverageScore'])) {
                        data.Data['AverageScore'] = Math.round(data.Data['AverageScore'] * 100) / 100;
                    }
                    $scope._activityDetail = data.Data;
                    if ($scope._activityDetail.EvaluationGroups.length > 0) {
                        setActivityGroupwise();
                    }
                    else {
                        global.slideModalShow('#performanceCenter', '.page-header');
                    }
                });

            };

            $scope.calculateEvaluation = function () {
                var total = 0;
                var totalLength = $scope._activityDetail.Activities.length;
                angular.forEach($scope._activityDetail.Activities, function (obj, key) {
                    if (obj.EvaluationPoint === 0 || obj.EvaluationPoint === '0' || obj.EvaluationPoint < 0) {
                        totalLength = totalLength - 1;
                    }
                    else {
                        total += parseInt(obj.EvaluationPoint);
                    }
                });

                if (totalLength < 1) {
                    return 0;
                }
                else {
                    return Math.round((total / totalLength) * 100) / 100;
                }
            };

            $scope.calculateEvaluationPerGroup = function (index) {
                if (index === undefined || index === null || $scope.evalGroupActivities[index] === null) {
                    return 0;
                }
                var total = 0;
                var totalLength = $scope.evalGroupActivities[index].length;
                angular.forEach($scope.evalGroupActivities[index], function (obj, key) {
                    if (obj.EvaluationPoint === null || obj.EvaluationPoint === 'null' || obj.EvaluationPoint < 0 || obj.EvaluationPoint === '-1' || obj.EvaluationPoint === '') {
                        totalLength = totalLength - 1;
                    }
                    else {
                        total += parseInt(obj.EvaluationPoint);
                    }
                });
                if (totalLength < 1) {
                    return 0;
                }
                else {
                    var t = Math.round((total / totalLength) * 100) / 100;
                    if (t < 0) {
                        return "N/A";
                    }
                    else {
                        return t;
                    }
                }
            };

            $scope.getActivityTotalWithEvaluationGroup = function () {
                var total = 0;
                var totalLength = $scope.evalGroupActivities.length;
                for (var i = 0; i < totalLength; i++) {
                    var subTotal = $scope.calculateEvaluationPerGroup(i);
                    if (subTotal === 0) {
                        totalLength = totalLength - 1;
                    }
                    else {
                        total += subTotal;
                    }
                }

                if (totalLength < 1) {
                    return 0;
                }
                else {
                    return Math.round((total / totalLength) * 100) / 100;
                }
            };
            //Get ALL Evaluations
            $scope.isEvaluation = false;
            var filterModel = {
                UserTimezone: global.userTimezoneOffset,
                PageNumber: 1,
                PageSize: 5,
                ShowAll: 0,
                SportsId: _sportsID,
                UserId: (_isParent) ? _selectedChildUserId : 0
            };

            var pagination = {};
            var getEvaluationAll = function () {
                $scope.moreVal = false;
                $scope.moreBack = false;
                API.getWithParams('/Scheduler/GetPlayerEvaluationList', filterModel, { ShowLoader: true }).then(function (result) {
                    var data = result.Data.PlayerLatestEvaluationModel;

                    if (data.length) {
                        pagination = result.Data.pagination;
                        var prvValue;
                        if (data.length >= 1) {
                            $scope.isEvaluation = true;
                        }

                        if (pagination.TotalRecords > filterModel.PageSize) {
                            $scope.moreVal = true;
                        }

                        if (pagination.PageNumber > 1) {
                            $scope.moreBack = true;
                        } else {
                            $scope.moreBack = false;
                        }

                        if (pagination.PageNumber == pagination.PageSize) {
                            $scope.moreVal = false;
                        }

                        for (var i = 0; i < data.length; i++) {
                            data[i].StartDate = moment.utc(data[i].StartDate).format('MMM DD , YYYY');
                        }

                        //for (var i = 0; i < data.length; i++) {
                        //    $scope.EvaluationResultlist.push(data[i]);
                        //}

                        $scope.EvaluationResultlist = data;

                        for (var i = 0; i < $scope.EvaluationResultlist.length; i++) {

                            if (typeof prvValue === 'undefined' || prvValue === '') {
                                prvValue = $scope.EvaluationResultlist[i].StartDate;
                            }
                            else {

                                if (prvValue === $scope.EvaluationResultlist[i].StartDate) {
                                    $scope.EvaluationResultlist[i].StartDate = '';
                                } else {
                                    prvValue = $scope.EvaluationResultlist[i].StartDate;
                                }
                            }

                            if (!isNaN($scope.EvaluationResultlist[i].TotalScore)) {
                                $scope.EvaluationResultlist[i].TotalScore = Math.round($scope.EvaluationResultlist[i].TotalScore * 100) / 100;
                            }

                            if (!isNaN($scope.EvaluationResultlist[i].AverageScore)) {
                                $scope.EvaluationResultlist[i].AverageScore = Math.round($scope.EvaluationResultlist[i].AverageScore * 100) / 100;
                            }
                        }

                        var firstEvaluation = $scope.EvaluationResultlist[0].TryoutId;
                        $scope._getEvaluation(firstEvaluation);
                    }

                });

            };

            $scope._getEvaluation = function (value) {

                $scope.tryoutId = value;
                for (var i = 0; i < $scope.EvaluationResultlist.length; i++) {
                    if ($scope.EvaluationResultlist[i].TryoutId === value) {
                        $scope.EvaluationAverage = $scope.EvaluationResultlist[i].EvaluationAverage;
                        if ($scope.EvaluationResultlist[i].AverageScore !== undefined && $scope.EvaluationResultlist[i].AverageScore !== null) {
                            $scope.AverageScore = Math.round($scope.EvaluationResultlist[i].AverageScore * 100) / 100;

                            $scope.StartDate = $scope.EvaluationResultlist[i].StartDate;
                            $scope.EventTitle = $scope.EvaluationResultlist[i].EventTitle;
                            $scope.OrgName = $scope.EvaluationResultlist[i].OrgName;
                            $scope.OrgCity = $scope.EvaluationResultlist[i].OrgCity;
                            $scope.OrgState = $scope.EvaluationResultlist[i].OrgState;
                        }
                    }
                }
            };

            $scope.MakeUserAvailableSliderCloseBtn = function () {
                global.slideModalShow('#MakeUserAvailableSlider', '.page-header', 'S');
                $('#MakeUserAvailableSlider.popupSlide').removeAttr('size');
            };

            ////getEvaluationAll();

            $scope.OrgListData = [];

            var weatherDataListCustom = [];
            $scope.weatherDataList = [];

            var getOrgidff = function () {
                $("#displayWeatherId").css("display", "block");

                var url = "";
                url = "/Invitation/GetMyOrganizationsAddressList";
                if (_isParent) {
                    url = "/Invitation/PlayerJoinedOrgAddressList/" + _selectedChildUserId;
                }

                API.get(url, { ShowLoader: true }).then(function (result) {

                    var data = result["Data"];

                    if (data && data.length > 0) {

                        function fn(city, org, id) {

                            $.simpleWeather({
                                zipcode: '',
                                //   woeid: '2487956', //2357536
                                location: city,
                                unit: 'f',
                                success: function (weather) {

                                    //console.log(weather);

                                    $scope.weatherDataList.push({
                                        id: id,
                                        organization: org,
                                        code: weather.code,
                                        temp: weather.temp,
                                        unitTemp: weather.units.temp,
                                        city: weather.city,
                                        region: weather.region,
                                        currently: weather.currently,
                                        altTemp: weather.alt.temp
                                    });
                                    $scope.$apply();
                                },
                                error: function (error) {
                                    $("#weather1").html('<p>' + error + '</p>');
                                }
                            });
                        }

                        function async(fn, n, o, i, callback) {
                            setTimeout(function () {
                                fn(n, o, i);
                                callback();
                            }, 500);
                        };

                        for (var i = 0; i < data.length; i++) {
                            async(fn, data[i].City, data[i].Value, data[i].Id, function () {
                                // console.log('async callback');
                            });
                        }

                    } else if ($scope.userCity) {

                        $.simpleWeather({
                            zipcode: '',
                            //   woeid: '2487956', //2357536
                            location: $scope.userCity,
                            unit: 'f',
                            success: function (weather) {


                                $scope.weatherDataList.push({
                                    //organization: org,
                                    code: weather.code,
                                    temp: weather.temp,
                                    unitTemp: weather.units.temp,
                                    city: weather.city,
                                    region: weather.region,
                                    currently: weather.currently,
                                    altTemp: weather.alt.temp
                                });

                                $scope.$apply();

                            },
                            error: function (error) {
                                $("#weather1").html('<p>' + error + '</p>');
                            }
                        });

                    }
                    else {
                        $("#displayWeatherId").css("display", "none");
                    }
                });

            };

            $scope.getOrgid = function (orgid) {

                //for (var i = 0; i <= $scope.OrgListData.length; i++) {
                //    if ($scope.OrgListData[i].Id === orgid) {
                //        $scope.Organization = $scope.OrgListData[i].Value;
                //        $scope.OrgId = $scope.OrgListData[i].Id;
                //        $.simpleWeather({
                //            zipcode: '',
                //            woeid: '2487956', //2357536
                //            location: $scope.OrgListData[i].City,
                //            unit: 'f',
                //            success: function (weather) {

                //                html = '<h2> <i class="icon-' + weather.code + '"></i>' + weather.temp + '&deg;' + weather.units.temp + '</h2>';
                //                html += '<ul><li>' + weather.city + ', ' + weather.region + '</li>';
                //                html += '<li class="currently">' + weather.currently + '</li>';
                //                html += '<li>' + weather.alt.temp + '&deg;C</li></ul>';


                //                $("#weather1").html(html);
                //            },
                //            error: function (error) {
                //                $("#weather1").html('<p>' + error + '</p>');
                //            }
                //        });
                //    }
                //}
            };

            $scope.next = function () {

                if (filterModel.PageNumber < pagination.TotalPages) {
                    filterModel.PageNumber++;
                    getEvaluationAll();

                }
            };

            $scope.prev = function () {
                if (filterModel.PageNumber >= 1) {
                    filterModel.PageNumber--;
                    getEvaluationAll();
                }
            }

            $scope.weatherTabControl = function (Id) {
                var thisTab = '#listOrgTab' + Id;
                var thisTabPanel = '#listOrgPanel' + Id;

                $('.listOrgTab').removeClass('select-tab');
                $(thisTab).addClass('select-tab');

                $('.weather').removeClass('show-tab');
                $(thisTabPanel).addClass('show-tab');
            }

            $("#performanceCenterCloseBtn").click(function (e) {
                //slideOn('#performanceCenter', '.page-header');
                global.slideModalShow('#performanceCenter', '.page-header', 'S');
                $('#performanceCenter.popupSlide').removeAttr('size');

            });

            $('#performanceCenterCompExp').click(function () {
                //slideExpand('#performanceCenter', '.page-header');
                global.slideModalMinMax('#performanceCenter', '.page-header', 'S');

            });

            $('.popupSlideBody').enscroll({
                showOnHover: true,
                verticalTrackClass: 'track',
                verticalHandleClass: 'handle'
            });

            //video tab

            $scope.videoCategory = {
                CategoryId: 0,
                VideoCategoryList: [],
                Pagination: {},
                SearchText: ''
            };
            var getVideoCategory = function () {
                var sendToObj = {};
                sendToObj.OrgId = 0;
                sendToObj.SportId = _sportsID;
                API.getWithParams('/Library/GetVideoCategory', sendToObj).then(function (data) {
                    $scope.videoCategory.VideoCategoryList = (data && data.Data) ? data.Data : [];
                    var modl =
                    {
                        "FileCategoryId": -1,
                        "FileCategoryName": "All Types",
                        "LookupName": "all types"
                    }
                    $scope.videoCategory.VideoCategoryList.push(modl);
                    $scope.videoCategory.CategoryId = -1;
                }, function (err) {
                });
            }; getVideoCategory();

            var _tempVideoPath = "";
            $scope.loadVideo = function () {
                $("#pcProfileVideo").html('');
                if ($scope._userInfo.HasProfileVideoPath !== null && $scope._userInfo.HasProfileVideoPath === true) {
                    _tempVideoPath = apiURL + "/Profile/GetVideo/" + _userId + "?access_token=" + localStorage._Token;
                    var videlem = document.createElement("video");
                    videlem.controls = "true";
                    var sourceMP4 = document.createElement("source");
                    sourceMP4.type = "video/mp4";
                    sourceMP4.src = _tempVideoPath;
                    videlem.appendChild(sourceMP4);
                    $("#pcProfileVideo").append(videlem);
                } else {
                    $scope.isVideoNotFound = true;
                }
            };

            ///player video section
            $scope.VideoSlider = function () {
                $scope.$broadcast('openVideoUploadSlider', {}, $scope.getVideoUrlList);
            };


            $scope.openVideoPlaySlider = function (item, index) {
                $scope.$broadcast('playProfileVideo', { Item: item, Index: index, VideoCategoryId: $scope.videoCategory.CategoryId });
            };
            $("#PlayProfileVideoCloseBtn").click(function (e) {

                $("#videoPreview").html('');
                global.slideModalShow('#PlayProfileVideo', '.page-header', 'S');
                $('#PlayProfileVideo.popupSlide').removeAttr('size');

            });

            $('#PlayProfileVideoCompExp').click(function () {
                //slideExpand('#performanceCenter', '.page-header');
                global.slideModalMinMax('#PlayProfileVideo', '.page-header', 'S');

            });

            //get player Stats Data
            var getPlayerStatsData = function () {
                if (!gameStatsForPlayerUrl) {
                    return;
                }

                var statUrl = "";
                statUrl = gameStatsForPlayerUrl + _userId + '/' + 0;
                if (_isParent) {
                    statUrl = gameStatsForPlayerUrl + _selectedChildUserId + '/' + 0;
                }
                API.get(statUrl).then(function (data) {
                    if (data.Data.length > 0) {
                        $scope.GameStatFieldList = data.Data;
                    }
                });
            };
            ////getPlayerStatsData();

            $scope.GetDetailsOfGameStats = function (seasonTeamId, TeamName) {
                if (!teamStatsForPlayerUrl) {
                    return;
                }
                $scope.SelectedTeamName = TeamName;

                var url = "";
                url = teamStatsForPlayerUrl + seasonTeamId + '/' + _userId;
                if (_isParent) {
                    url = teamStatsForPlayerUrl + seasonTeamId + '/' + _selectedChildUserId;
                }
                API.get(url, { ShowLoader: true }).then(function (data) {
                    if (data.Data != null && data.Data.length > 0) {
                        $scope.GameStatPlayerList = data.Data;
                    }
                });
                global.slideModalShow('#PlayerGameStat', '.page-header', 'L');
            }

            $scope.PlayerGameStatCloseBtn = function (e) {
                global.slideModalShow('#PlayerGameStat', '.page-header', 'L');
                $('#PlayerGameStat.popupSlide').removeAttr('size');
            };

            $scope.PlayerGameStatCompExp = function () {
                global.slideModalMinMax('#PlayerGameStat', '.page-header', 'L');
            };

            $scope.testAppUrl = function () {
                location.assign(baseURL + '/Web/AppLogin');
            }
            global.sliderResize();

            //start KPM

            $scope.monthList = [
                { Id: -1, Month: 'All Month', Value: 30 },
                { Id: 1, Month: 'January', Value: 31 },
                { Id: 2, Month: 'February', Value: 28 },
                { Id: 3, Month: 'March', Value: 31 },
                { Id: 4, Month: 'April', Value: 30 },
                { Id: 5, Month: 'May', Value: 31 },
                { Id: 6, Month: 'June', Value: 30 },
                { Id: 7, Month: 'July', Value: 31 },
                { Id: 8, Month: 'August', Value: 31 },
                { Id: 9, Month: 'September', Value: 30 },
                { Id: 10, Month: 'October', Value: 31 },
                { Id: 11, Month: 'November', Value: 30 },
                { Id: 12, Month: 'December', Value: 31 }
            ];
            $scope.yearList = [];
            for (var i = 2015; i <= new Date().getFullYear(); i++) {
                $scope.yearList.push({ Id: i, Value: i })
            }

            $scope._KPMReportParam = {
                KpmId: '',
                Year: (new Date()).getFullYear(),
                Month: '',
                UserId: (localStorage._UserType == "Parent") ? localStorage._SelectedChlidUserId : _userId,
                MtId: 0
            }

            $scope._selectedKpmType = "";

            //filter lookUpKPMLit
            var filterOptions = {
                Page: 1,
                PageSize: 100,
                Direction: '',
                Field: '',
                SearchText: "",
                OwnerUserId: (localStorage._UserType == "Parent") ? localStorage._SelectedChlidUserId : _userId,
                Organization: null,
                SportsId: _sportsID
            };
            $scope.isMeasurementType = false;
            var GetKpmList = function () {

                API.getWithParams('/KPM/GetKpm/', filterOptions).then(function (data) {

                    $scope.lookUpKPMList = data.Data.Kpm;

                    $scope._KPMReportParam.Year = (new Date()).getFullYear();//$scope.yearList[0].Id;
                    $scope._KPMReportParam.Month = $scope.monthList[0].Id;
                    $scope._KPMReportParam.KpmId = ($scope.lookUpKPMList.length > 0) ? $scope.lookUpKPMList[0].KpmId : '';

                    var lookUpName = global.getMatchedPropertyByProperty($scope.lookUpKPMList, "KpmId", $scope._KPMReportParam.KpmId, "KpmTypeLookUpName");


                    $scope._selectedKpmType = lookUpName;
                    $scope.checkBiomegtricKpmList = false;

                    if (lookUpName == "biometrics") {
                        $scope._selectedKpmType = "biometrics";
                        $scope.checkBiomegtricKpmList = true;
                        getBiometricsKpmReport();
                        chartOptionsForBiometric();
                    }
                    else if (lookUpName === "exercise" || lookUpName === "drill") {
                        $scope._selectedKpmType = "activity";
                        getActivityKpmReport();
                        //chartOptionsForActivity();
                    }

                });
            };

            ////GetKpmList();

            var getBiometricsKpmReport = function (obj) {
                API.get('/KPM/GetBiometricsKpmReports/'
                    + $scope._KPMReportParam.KpmId + "/"
                    + $scope._KPMReportParam.Year + "/"
                    + $scope._KPMReportParam.Month + "/"
                    + $scope._KPMReportParam.UserId).then(function (data) {
                        $scope.kpmReportList = data.Data;
                    });
            };

            $scope._kpmReportData = {};
            $scope.lookUpMeasurmentTypeList = [];
            $scope.currentUnit = '';
            var getActivityKpmReport = function () {
                API.get('/KPM/GetActivityKpmReports/' + $scope._KPMReportParam.KpmId + "/" + $scope._KPMReportParam.Year + "/"
                    + $scope._KPMReportParam.Month + "/" + $scope._KPMReportParam.UserId).then(function (data) {

                        $scope.seriesArrayMeasuredValueDisplay = [];

                        if (data && data.Data) {

                            $scope._kpmReportData = data.Data;

                            //console.log(JSON.stringify($scope._kpmReportData));

                            //if ($scope._kpmReportData && $scope._kpmReportData.MeasurementTypes && $scope._kpmReportData.MeasurementTypes.length > 0) {
                            //	$scope.lookUpMeasurmentTypeList = $scope._kpmReportData.MeasurementTypes;
                            //	$scope._KPMReportParam.MtId = $scope.lookUpMeasurmentTypeList[0].MeasurementNumber;
                            //	$scope.displayMeasurmentTypeValue();
                            //} else {
                            //	$scope.lookUpMeasurmentTypeList = [];
                            //	$scope.currentUnit = '';
                            //}

                            if ($scope._kpmReportData && ($scope._kpmReportData.MeasurementTypeName1 || $scope._kpmReportData.MeasurementTypeName2 || $scope._kpmReportData.MeasurementTypeName3)) {
                                //$scope.lookUpMeasurmentTypeList = $scope._kpmReportData.MeasurementTypes;
                                //$scope._KPMReportParam.MtId = $scope.lookUpMeasurmentTypeList[0].MeasurementNumber;

                                if ($scope._kpmReportData.DefaultRankingMeasurement == 1) {
                                    $scope._KPMReportParam.MtId = 1;
                                }
                                if ($scope._kpmReportData.DefaultRankingMeasurement == 2) {
                                    $scope._KPMReportParam.MtId = 2;
                                }
                                if ($scope._kpmReportData.DefaultRankingMeasurement == 3) {
                                    $scope._KPMReportParam.MtId = 3;
                                }
                                $scope.displayMeasurmentTypeValue();
                            } else {
                                $scope.lookUpMeasurmentTypeList = [];
                                $scope.currentUnit = '';
                            }

                            chartOptionsForActivity();
                        }

                    });
            }

            $scope.GetBiometricsKpmReportsList = function () {
                $scope.checkBiomegtricKpmList = false;
                $scope.isMeasurementType = false;
                $scope.currentUnit = '';
                var lookUpName = global.getMatchedPropertyByProperty($scope.lookUpKPMList, "KpmId", $scope._KPMReportParam.KpmId, "KpmTypeLookUpName");

                if (lookUpName == "biometrics") {
                    $scope._selectedKpmType = "biometrics";
                    $scope.checkBiomegtricKpmList = true;
                    getBiometricsKpmReport();
                    chartOptionsForBiometric();
                }
                else if (lookUpName === "exercise" || lookUpName === "drill") {
                    $scope.isMeasurementType = true;
                    $scope._selectedKpmType = "activity";
                    getActivityKpmReport();
                    //chartOptionsForActivity();
                }
            };
            // chart options
            $scope.chartType = 'line';
            var chartOptionsForBiometric = function () {

                $scope.chartOptions = {
                    title: {
                        position: "bottom",
                        text: "KPM Chart",
                        font: "12px sans-serif",
                    },
                    legend: {
                        visible: true
                    },
                    seriesDefaults: {
                        type: "line",
                        labels: {
                            visible: false,
                            template: "#= category #: #= value#"
                        }
                    },
                    series: [{
                        type: $scope.chartType,
                        field: "MeasuredValue",
                        categoryField: "DisplayDateTimeFormate"
                    }],
                    categoryAxis: {
                        labels: {
                            rotation: "auto"
                        }
                    },
                    valueAxis: {
                        title: {
                            text: "Measurements",
                            font: "12px sans-serif"
                        }
                    },
                    tooltip: {
                        visible: true,
                        template: "#= value #<br/>#= category # "
                    },

                };
            };

            $scope.seriesArrayMeasuredValueDisplay = [];
            $scope.categoriesArray = [];

            var chartOptionsForActivity = function () {

                $scope.chartOptions = {
                    //renderAs: "canvas",
                    //theme: "blueopal",
                    title: {
                        position: "bottom",
                        text: "KPM Chart",
                        font: "12px sans-serif",
                    },
                    legend: {
                        visible: true,
                        position: 'bottom'
                    },
                    seriesDefaults: {
                        type: $scope.chartType, //"line",
                        labels: {
                            visible: false,
                            template: "#= category #: #= value#"
                        }
                    },
                    series: $scope.seriesArrayMeasuredValueDisplay,
                    categoryAxis: {
                        // categories: ['6/2', '6/2', '6/2', '6/5'],
                        categories: $scope.categoriesArray,
                        labels: {
                            rotation: "auto"
                        },
                        title: {
                            text: "",
                            font: "12px sans-serif"
                        }
                    },
                    valueAxis: {
                        title: {
                            text: "Measurements (Unit:-" + $scope.currentUnit + ")",
                            font: "13px sans-serif"
                        }
                    },
                    tooltip: {
                        visible: true,
                        template: "#= value #  " + $scope.currentUnit + " <br/>#= category #",
                    }
                };

                $("#kpmChartWrap").html("").append('<div kendo-chart k-options="chartOptions" k-data-source="_kpmReportData.Measurements" id="kpmChart"></div>');
                $compile($("#kpmChartWrap").contents())($scope);

            };

            $scope.UploadProfileVideo = function () {

                $scope.$broadcast('openVideoUploadSlider', {});
            };

            $scope.SelectChartType = function (chartType) {
                chartOptionsForActivity();
                var chart = $("#kpmChart").data("kendoChart");
                $scope.chartType = chartType;
                //chart.options.series[0].type = '';
                chart.options.series[0].type = chartType;
                chart.refresh();
            };

            $scope.displayMeasurmentTypeValue = function () {

                $scope.seriesArrayMeasuredValueDisplay = [];
                //var model = {
                //    type: $scope.chartType,
                //    field: "MeasuredValue" + $scope._KPMReportParam.MtId,
                //    categoryField: "DisplayDateTimeFormate"               
                //};

                var dataArray = [];
                var categoriesArray = [];
                $scope.categoriesArray = [];

                angular.forEach($scope._kpmReportData.Measurements, function (item, index) {

                    if (item.DefaultRankingMeasurement == 1) {
                        dataArray.push(item['MeasuredValue' + 1]);
                        categoriesArray.push(item.DisplayDateTimeFormate);
                    }
                    if (item.DefaultRankingMeasurement == 2) {
                        dataArray.push(item['MeasuredValue' + 2]);
                        categoriesArray.push(item.DisplayDateTimeFormate);
                    }
                    if (item.DefaultRankingMeasurement == 3) {
                        dataArray.push(item['MeasuredValue' + 3]);
                        categoriesArray.push(item.DisplayDateTimeFormate);
                    }

                });

                $scope.categoriesArray = categoriesArray;

                var model = { name: "Measured Date", data: dataArray };
                $scope.seriesArrayMeasuredValueDisplay.push(model);
                //$scope.currentUnit = global.getMatchedPropertyByProperty($scope._kpmReportData.MeasurementTypes, "MeasurementNumber", $scope._KPMReportParam.MtId, "Unit");
                if ($scope._kpmReportData.DefaultRankingMeasurement == 1) {
                    $scope.currentUnit = $scope._kpmReportData.UnitName1;
                }
                if ($scope._kpmReportData.DefaultRankingMeasurement == 2) {
                    $scope.currentUnit = $scope._kpmReportData.UnitName2;
                }
                if ($scope._kpmReportData.DefaultRankingMeasurement == 3) {
                    $scope.currentUnit = $scope._kpmReportData.UnitName3
                }
                chartOptionsForActivity();
            };

            $(window).resize(function () {
                if ($scope.isTabNMob) {
                    var myAgendaOffset = $('.main-content').offset().top;
                    var winHeight = $(window).height();
                    var reqHeight = winHeight - myAgendaOffset;
                    $('.km-pane-wrapper').css({ 'height': reqHeight });
                }
            });
            $scope.kpmFirstload = function () {
                if ($scope.lookUpKPMList.length > 0) {
                    setTimeout(function () {
                        try {
                            var chart = $("#kpmChart").data("kendoChart");
                            chart.options.series[0].type = $scope.chartType;
                            chart.refresh();
                        } catch (e) {
                            console.log(e);
                        }
                    }, 100);
                }
            };
            $scope.evaluationFirstload = function () {
                setTimeout(function () {
                    $('.result-list-wraper').enscroll({
                        showOnHover: true,
                        verticalTrackClass: 'track',
                        verticalHandleClass: 'handle'
                    });

                }, 100);
            };

            //End KPM

            $scope.videoListWithThumb = [];
            $scope.getVideoUrlList = function () {

                $scope.listOfURL = [];
                $scope.videoListWithThumb = [];
                var sendToObj = {
                    UserId: 0,
                    OrgId: 0,
                    SportsId: _sportsID,
                    PageNumber: 1,
                    PageSize: 12,
                    ShowAll: false,
                    SearchText: $scope.videoCategory.SearchText,
                    FileCategoryId: ($scope.videoCategory.CategoryId == -1 || !$scope.videoCategory.CategoryId) ? 0 : $scope.videoCategory.CategoryId,
                    GetVideosOfYear: $scope.videoCategory.GetVideosOfYear,
                    GetVideosOfMonth: $scope.videoCategory.GetVideosOfMonth
                };

                if (_isParent) {
                    sendToObj.UserId = _selectedChildUserId;
                }
                API.getWithParams("/Library/GetUserProfileVideosV2", sendToObj).then(function (data) {

                    if (data && data.Data) {
                        $scope.listOfURL = data['Data'];

                        $scope.videoListWithThumb = data['Data'];
                        $scope.videoCategory.Pagination = data['Pagination'];

                        function set2(yurl, index) {

                            if (yurl && yurl.indexOf('youtube.com') > -1) {

                                var name = '';
                                var url = ''

                                name = 'v';
                                url = yurl;

                                name = name.replace(/[\[]/, "\\[").replace(/[\]]/, "\\]");
                                var regex = new RegExp("[\\?&]" + name + "=([^&#]*)");
                                var results = regex.exec(url);
                                var thumb = results === null ? "" : decodeURIComponent(results[1].replace(/\+/g, " "));

                                url = 'http://img.youtube.com/vi/' + thumb + '/default.jpg';
                                $scope.videoListWithThumb[index].ThumbImg = url;
                                $scope.$apply();
                                return url;
                            }

                        }

                        function async(set2, fileUrl, index, callback) {
                            setTimeout(function () {
                                var timg = set2(fileUrl, index);
                                callback(timg);
                            }, 500);
                        }

                        for (var i = 0; i < $scope.videoListWithThumb.length; i++) {
                            async(set2, $scope.videoListWithThumb[i].FileUrl, i, function (timg) {
                                // console.log('call back');
                                //if ($scope.videoListWithThumb[i].IsPrimary && $scope.videoListWithThumb[i].IsPrimary == true) {
                                //    $scope.playIndex = i;
                                //} else {
                                //    $scope.playIndex = 0;
                                //}
                            });
                        }
                    }

                    //for correct video element adjustment
                    setTimeout(function () {
                        widthAdjuster();
                    }, 500);

                });
            };

            $scope.deleteLibraryFiles = function (item) {
                if (confirm('Are you sure want to delete?')) {
                    var apiUrl = '';
                    apiUrl = '/Library/DeleteLibraryFiles?id=' + item.UserLibraryId;

                    API.delete(apiUrl).then(function () {
                        $scope.getVideoUrlList();
                    });
                }
            };

            $scope._videoCategoryChange = function () {
                $scope.getVideoUrlList();
            };

            //Reset Video Search Filter
            $scope._resetFilter = function () {
                $scope.videoCategory.GetVideosOfYear = '';
                $scope.videoCategory.GetVideosOfMonth = '';
                $scope.videoCategory.SearchText = '';
                $scope.videoCategory.CategoryId = -1;

                $scope.getVideoUrlList();
            };

            $scope._editVideoDetail = function (item) {
                var editVideo = {
                    UserId: _userId,
                    UserLibraryId: item.UserLibraryId,
                    FileTitle: item.FileTitle,
                    Description: item.Description,
                    ThumbnailPath: item.ThumbnailPath,
                    FileGuid: item.FileGuid,
                    IsUrl: item.IsUrl,
                    FileType: item.FileType,
                    FileUrl: item.FileUrl
                };
                $scope.$broadcast('EditVideoSliderFromCoach', editVideo, $scope.getVideoUrlListByUserId);

            };

            $scope.$on('eventEmitedNameVideoEdit', function (event, data) {
                $scope.getVideoUrlList();
            });

            if (localStorage._UserType == "Player" || localStorage._UserType == "Parent") {
                $scope.getVideoUrlList();
            }
            var GetOrgList = function () {
                var url = "/Invitation/getmyorganizations";
                if (_isParent) {
                    url = "/Invitation/getmyorganizations" + "?userId=" + _selectedChildUserId;
                }
                API.get(url, false).then(function (data) {
                    //$scope.OrgList = data;
                    $scope.OrgList = data.Data;
                });
            }

            var GetDocTypeList = function (isInit) {
                API.get("/DocType").then(function (data) {
                    $scope.DocumentTypeList = data;
                    if (isInit) {
                        $scope.PerDocument.DocTypeId = ($scope.DocumentTypeList.length > 0) ? $scope.DocumentTypeList[0].Id : '';
                    }
                });
            }
            var GetDocumentList = function () {
                API.get("/Profile/GetUserDocument" + "?_userId").then(function (data) {
                    $scope.DocumentList = data.Data;
                })
            };

            $scope.listOfImages = [];
            $scope.getProfileImagesList = function () {
                $scope.listOfImages = [];
                var imageUrl = "";
                imageUrl = '/Library/GetUserProfileImages/' + _sportsID;
                if (_isParent) {
                    imageUrl = "/Library/GetUserProfileImagesByUserId/" + _selectedChildUserId + "/" + _sportsID;
                }
                API.get(imageUrl).then(function (data) {
                    $scope.listOfImages = data.Data;
                    if ($scope.listOfImages && $scope.listOfImages.length > 0) {
                        //$scope.imgPath = $scope.listOfImages[0].FilePath;
                    }
                })
            };

            var _cleanDocumentForm = function () {

                angular.forEach($scope.OrgList, function (d, k) {
                    $scope.OrgList[k].DocSharedOrgs = false;
                });


                $scope.PerDocument.DocName = '',
                    $scope.message = '';

            };

            $scope.close = function () {

                _cleanDocumentForm();

            };
            //Image Upload

            $scope.uploadImage = function () {
                $scope.$broadcast('uploadImageSlider', {}, $scope.getProfileImagesList);
            };

            $scope._editImage = function (item) {
                var editImage = {
                    UserId: item.UserId,
                    FilePath: item.FilePath,
                    FileTitle: item.FileTitle,
                    UserLibraryId: item.UserLibraryId,
                    Description: item.Description
                };
                $scope.$broadcast('EditImageSliderFromCoach', editImage, $scope.getProfileImagesListByUserId);

            };

            $scope.deleteImage = function (item) {
                if (confirm('Are you sure want to delete?')) {

                    var apiUrl = '';
                    apiUrl = '/Library/DeleteLibraryFiles?id=' + item.UserLibraryId;

                    API.delete(apiUrl).then(function () {
                        $scope.getProfileImagesList();
                    });
                }
            };

            $scope.$on('eventEmitedNameImageEdit', function (event, data) {
                $scope.getProfileImagesList();
            });
            GetOrgList();
            $scope.docUpload = function () {
                $scope.PerDocument.ShareWithRecCoach = false;
                _cleanDocumentForm();

                angular.forEach($scope.OrgList, function (d, k) {
                    $scope.OrgList[k].DocSharedOrgs = false;
                });

                $scope.Title = "Upload Document";
                GetDocTypeList(true);
                //$("#upload-doc").modal('show');
                global.slideModalShow('#DocumentUploadSlider', '.page-header', 'S');
            }

            $scope.deleteDoc = function (docTypeId) {

                if (confirm('Do you want to delete?')) {
                    var url = "/Profile/DelUserDocument/" + docTypeId;
                    if (_isParent) {
                        url = "/Profile/DelUserDocument/" + docTypeId + "/" + _selectedChildUserId;
                    }

                    API.delete(url).then(function (r, s) {
                        GetDocumentList();
                    });
                }
            }

            $scope.$on('eventEmitedNameImageEdit', function (event, data) {
                $scope.getProfileImagesList();
            });

            $scope.UpdateDocument = function () {
                $scope.PerDocument.DocSharedOrgs = [];
                angular.forEach($scope.OrgList, function (data, key) {

                    if (data.DocSharedOrgs === true) {
                        $scope.PerDocument.DocSharedOrgs.push(data.Id);
                    }
                    else if (data.DocSharedOrgs === false) {
                        $scope.PerDocument.DocSharedOrgs.indexOf(data.Id);
                    }
                });
                if (_isParent) {
                    $scope.PerDocument.UserId = _selectedChildUserId;
                }

                if ($scope.DocumentTypeList.length > 0) {
                    var name = global.getMatchedPropertyByProperty($scope.DocumentTypeList, "Id", $scope.PerDocument.DocTypeId, "Value");
                    $scope.PerDocument.DocTypeName = name;
                }
                API.post("/Profile/EditUserDocument", JSON.stringify($scope.PerDocument)).then(function (data) {
                    global.slideModalShow('#DocumentEditSlider', '.page-header', 'M');
                    $('#DocumentEditSlider.popupSlide').removeAttr('size');
                    _cleanDocumentForm();
                    GetDocumentList();

                });

            };

            $scope.EditDocument = function (item) {
                $scope.Title = "Update Document";
                GetDocTypeList(false);
                angular.copy(item, $scope.PerDocument);
                //$scope.PerDocument.DoctypeId = item.DocumentTypeId;
                $scope.PerDocument.PreviousDocTypeId = item.DocTypeId;
                angular.forEach($scope.OrgList, function (d, k) {
                    $scope.OrgList[k].DocSharedOrgs = false;
                });

                angular.forEach($scope.OrgList, function (obj, key) {
                    angular.forEach(item.DocSharedOrgs, function (v, k) {
                        if (obj.Id == parseInt(v)) {
                            $scope.OrgList[key].DocSharedOrgs = true;

                        }
                    });

                });

                //$("#update-doc").modal('show');
                global.slideModalShow('#DocumentEditSlider', '.page-header', 'M');
            };

            // download file 
            $scope._downloadUserDoc = function (docId, filename) {
                downloadBlockUI.start('downloading....');
                $http({
                    method: 'GET',
                    cache: false,
                    url: apiURL + '/Profile/DownloadUserDocument/' + docId,
                    responseType: 'arraybuffer',
                    headers: {
                        'Content-Type': 'application/json; charset=utf-8'
                    }
                }).success(function (data, status) {
                    var contentType = 'application/octet-stream';
                    var success = false;
                    try {
                        if (typeof Blob !== "function") {
                            console.log("Bob !function");
                        }
                        var blob = new Blob([data], { type: contentType });
                        if (navigator.msSaveBlob)
                            navigator.msSaveBlob(blob, filename);
                        else {
                            // Try using other saveBlob implementations, if available
                            var saveBlob = navigator.webkitSaveBlob || navigator.mozSaveBlob || navigator.saveBlob;
                            if (saveBlob === undefined) throw "Not supported";
                            saveBlob(blob, filename);
                        }
                        downloadBlockUI.stop();
                        success = true;
                    } catch (ex) {
                        console.log("Method failed with the following exception:");
                        downloadBlockUI.stop();
                        console.log(ex);
                    }
                    if (!success) {
                        var urlCreator = window.URL || window.webkitURL || window.mozURL || window.msURL;
                        if (urlCreator) {
                            // Try to use a download link
                            var link = document.createElement('a');
                            if ('download' in link) {
                                // Try to simulate a click
                                try {
                                    // Prepare a  URL
                                    var blob = new Blob([data], { type: contentType });
                                    var url = urlCreator.createObjectURL(blob);
                                    link.setAttribute('href', url);
                                    // Set the download attribute (Supported in Chrome 14+ / Firefox 20+)
                                    link.setAttribute("download", filename);
                                    // Simulate clicking the download link
                                    var event = document.createEvent('MouseEvents');
                                    event.initMouseEvent('click', true, true, window, 1, 0, 0, 0, 0, false, false, false, false, 0, null);
                                    link.dispatchEvent(event);
                                    success = true;
                                    downloadBlockUI.stop();
                                } catch (ex) {
                                    console.log("Download link method with simulated click failed with the following exception:");
                                    console.log(ex);
                                    downloadBlockUI.stop();
                                }
                            }
                            if (!success) {
                                // Fallback to window.location method
                                try {
                                    // Use application/octet-stream when using window.location to force download                        
                                    var blob = new Blob([data], { type: octetStreamMime });
                                    var url = urlCreator.createObjectURL(blob);
                                    window.location = url;
                                    success = true;
                                    downloadBlockUI.stop();
                                } catch (ex) {
                                    console.log("Download link method with window.location failed with the following exception:");
                                    console.log(ex);
                                    downloadBlockUI.stop();
                                }
                            }
                        }
                    }
                    if (!success) {
                        // Fallback to window.open method
                        console.log("No methods worked for saving the arraybuffer, using last resort window.open");
                        window.open(baseURL, '_blank', '');
                        downloadBlockUI.stop();
                    }
                    downloadBlockUI.stop();
                }).error(function (data, status) {
                    console.log("Request failed with status: " + status);
                    downloadBlockUI.stop();
                    inform.add('Could not download this file.', { "type": "danger", "ttl": 3000 });
                });
            };

            $scope.upload = [];
            $scope.onFileSelect = function ($files) {
                if (_isParent) {
                    $scope.PerDocument.UserId = _selectedChildUserId;
                }
                $scope.saveDocument = function () {
                    $scope.PerDocument.DocSharedOrgs = [];

                    angular.forEach($scope.OrgList, function (data, key) {
                        if (data.DocSharedOrgs === true) {
                            $scope.PerDocument.DocSharedOrgs.push(data.Id);
                        }

                    });

                    for (var i = 0; i < $files.length; i++) {
                        var $file = $files[i];
                        $scope.file = $files[i];

                        $scope.PerDocument.DocName = $scope.file.name;

                        (function (index) {
                            $scope.upload[index] = $upload.upload({
                                url: apiURL + "/Profile/UploadUserDocument", // webapi url
                                method: "POST",
                                data: { fileUploadObj: $scope.PerDocument },
                                file: $file
                            }).progress(function (evt) {
                                // get upload percentage
                            }).success(function (data, status, headers, config) {
                                //$("#upload-doc").modal('hide');
                                inform.add("Request successful!!", { "type": "success", "ttl": 3000 });
                                _cleanDocumentForm();
                                GetDocumentList();
                                global.slideModalShow('#DocumentUploadSlider', '.page-header', 'M');
                                $('#DocumentUploadSlider.popupSlide').removeAttr('size');
                                $scope.$emit('eventEmitedName', null);

                            }).error(function (data, status, headers, config) {
                                //file failed to upload
                                // alert(data);
                                //   if (typeof data === 'object' && data['IsError'] === true) {
                                var html = '';
                                html += data + '<br/>';

                                inform.add(html, { "type": "danger", "ttl": 0, "html": true });
                                //    }

                            });

                        })(i);

                    }
                }

                $scope.abortUpload = function (index) {
                    $scope.upload[index].abort();
                }
            }

            $scope.DocumentUploadSliderCloseBtn = function () {
                global.slideModalShow('#DocumentUploadSlider', '.page-header', 'S');
                $('#DocumentUploadSlider.popupSlide').attr('size', '');
            };

            $scope.DocumentUploadSliderCompExp = function () {
                global.slideModalMinMax('#DocumentUploadSlider', '.page-header', 'S');

            };

            $scope.DocumentEditSliderCloseBtn = function () {
                global.slideModalShow('#DocumentEditSlider', '.page-header', 'M');
                $('#DocumentEditSlider.popupSlide').attr('size', '');
            };

            $scope.DocumentEditSliderCompExp = function () {
                global.slideModalMinMax('#DocumentEditSlider', '.page-header', 'M');
            };


            $scope.$on('eventEmitedName', function (event, data) {
                $scope.onFileSelect(null);
                $scope.PerDocument.DocName = [];
                $scope.PerDocument.DocTypeId = '';
                angular.element(document.querySelector("#nameOfSelectedFilePlayer")).val("");
                $('nameOfSelectedFilePlayer').val(null);
                GetDocumentList();
            });
            //$scope.getProfileImagesList();

            $scope.openImagePlaySlider = function (item, index) {

                $scope.$broadcast('PreviewProfileImages', { UserId: _userId, Index: index });

            };



            /*Show popup if email is not verified after login*/
            global.showEmailVerifyAlert();

            //load section separately
            $scope.loadImageSection = function () {
                $scope.getProfileImagesList();
            }
            $scope.loadDocument = function () {
                GetDocumentList();
            }

            $scope.loadKpmSection = function () {
                GetKpmList();
            }

            $scope.loadStatsSection = function () {
                getPlayerStatsData();
            }

            $scope.loadEvaluationSection = function () {
                getEvaluationAll();
            }

            $scope._pendingPaymetList = [];
            $scope._totalPadingAmount = 0;

            var getOrgMembershipBillPlayer = function () {
                var requestModel = {};
                requestModel.BillState = 'pending';
                requestModel.ShowAll = 1;
                API.getWithParams("/OrgMembership/OrgMembershipBillPlayer", requestModel, { ShowLoader: true }).then(function (data) {
                    $scope._pendingPaymetList = [];
                    angular.copy(data.Data.OrgMembershipBill, $scope._pendingPaymetList);
                    if ($scope._pendingPaymetList.length > 0) {
                        for (var i = 0; i < $scope._pendingPaymetList.length; i++) {
                            $scope._totalPadingAmount += $scope._pendingPaymetList[i].BillTotalAmt;
                        }
                    }

                    //} else {
                    //    if ($scope.pendingPaymetList.length) {
                    //        $scope.TotalPadingAmount += $scope.pendingPaymetList[0].BillTotalAmt;
                    //        $scope.isPaySingle = true;
                    //    }
                    //}
                    //$scope._totalPadingAmount = 50;
                });
            }; getOrgMembershipBillPlayer();

            $scope.goToPlayerMembershipPayments = function (item) {
                location.assign(baseURL + "/user-p#/playerMembershipPayments");
            };

            //for correct video element adjustment
            function widthAdjuster() {
                wrapperWidth = $('.videoInformation').width(),
                    divider = 190,
                    remainder = wrapperWidth % divider,
                    noOfDiv = (wrapperWidth - remainder) / divider,
                    gutterVal = parseInt(remainder / noOfDiv);
                //$('.video-div').css({ 'margin-left': parseInt(gutterVal / 2) - 2, 'margin-right': parseInt(gutterVal / 2) - 1 });
            };

            $(window).resize(function () {
                setTimeout(function () {
                    widthAdjuster();
                }, 500);
            });


            // Profile Completion report
            $scope._pcr = [];
            var getProfileCompletionReport = function () {
                API.get("/Profile/GetPlayerProfileCompletionReport").then(function (data) {
                    $scope._pcr = data.Data.ProfileWeightageResult; //.filter(function (o) { return o.CompletedPercent <= 0; });
                    $scope.profileCompletedPercent = data.Data.ProfileCompletionResult.TotalCompletedPercent;

                });
            }
            getProfileCompletionReport();

            $scope.gotoProfileToFillData = function (lookupname) {
                //window.location = baseURL + "/user-p#/playerprofile?fillups=" + lookupname;
                var profileUrl = "/playerprofile?fillups=" + lookupname;
                $location.url(profileUrl);

            }

            // percent type fix for angular in kendo progress bar
            $scope.progressBarOptions = {
                //var pb = $("#progressbar").kendoProgressBar({
                //    type: "chunk",
                //    chunkCount: 5,
                //    min: 0,
                //    max: 5,
                //    value: 2
                //}).data("kendoProgressBar");

                type: "percent",

                change: function (e) {
                    if (e.value < 20) {
                        this.progressWrapper.css({
                            "background-color": "#e74540",
                            "border-color": "#e74540"
                        });
                    } else if (e.value <= 40) {
                        this.progressWrapper.css({
                            "background-color": "#ead12c",
                            "border-color": "#ead12c"
                        });
                    } else if (e.value <= 60) {
                        this.progressWrapper.css({
                            "background-color": "#ffaf3f",
                            "border-color": "#ffaf3f"
                        });
                    } else if (e.value <= 80) {
                        this.progressWrapper.css({
                            "background-color": "#70c7fd",
                            "border-color": "#70c7fd"
                        });
                    } else if (e.value <= 99) {
                        this.progressWrapper.css({
                            "background-color": "#2b83ba",
                            "border-color": "#2b83ba"
                        });
                    } else {
                        this.progressWrapper.css({
                            "background-color": "#009900",
                            "border-color": "#009900"
                        });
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
            }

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
            }

            //Player activity note
            $scope.playerActivityNote = "";
            $scope.playerActivityName = "";
            $scope.openPlayerActivityNoteSlider = function (activityName, note) {
                $scope.playerActivityName = activityName;
                $scope.playerActivityNote = note;
                global.slideModalShow("#PlayerActivityNoteViewSlider", '.page-header', 'S');
            }


            //PbTemplate coach summary

            var initPbTemplateSummary = function () {
                $scope.pbTemplateSummary = {
                    Strength: "",
                    Weakness: "",
                    ActionPlan: "",
                    CoachNotes: ""
                };
            }
            initPbTemplateSummary();

            $scope.getPbTemplateCoachSummary = function (tryoutId) {
                API.get("/ProgramBuilder/GetPbTemplateCoachSummary/" + tryoutId).then(function (data) {
                    initPbTemplateSummary();
                    if (data.Data) {
                        $scope.pbTemplateSummary.Strength = data.Data.Strength;
                        $scope.pbTemplateSummary.Weakness = data.Data.Weakness;
                        $scope.pbTemplateSummary.ActionPlan = data.Data.ActionPlan;
                    }
                    global.slideModalShow("#ProgramSummaryPlanSlider", '.page-header', 'S');
                });
            }

        }]);
})();