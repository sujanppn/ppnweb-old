
(function () {
    angular.module('ParentModuleSPA').controller('ParentPerformanceCenterCtrl', ['$scope', 'API', '$window', 'blockUI', '$timeout', 'inform', '$compile',
        function ($scope, API, $window, blockUI, $timeout, inform, $compile) {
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
            $scope.userCity = '';
            var _username = $("#_user").val();
            $scope._userInfo = {};
            var dummyUserImage = baseURL + '/Content/images/dummy-profile-img.png';
            $scope.isProgramExecuteEnabled = false;
            $scope.weatherCustom = {};
            var _userId = 0;
            if (localStorage._UserId) {
                _userId = localStorage._UserId;
            }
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

                API.get("/Profile/PlayerPublicProfile?sportsId=" + _sportsID + '&userTimezone=' + global.userTimezoneOffset).then(function (data) {

                    data = data.Data;
                    if (data != null && data != undefined) {
                        $scope.userCity = data.City;
                        if (data.UserProfileImage !== "") {
                            $scope.UserProfileImage = data.UserProfileImage;
                        }
                        $scope._userInfo = data;
                        $scope._userInfo.DateOfBirth = moment($scope._userInfo.BirthDate).format('MMM DD , YYYY');

                        if ($scope._userInfo.Age != 0 && $scope._userInfo.Age != null) {
                            $scope._userInfo.Age = "[" + "Age" + " " + $scope._userInfo.Age + "]";
                        }
                        else {
                            $scope._userInfo.Age = '';
                        };

                        setTimeout(function () {
                            $("#playerProfileImageId").attr("src", localStorage._ProfileImage + "?dt=" + (new Date).getTime().toString());
                        }, 0);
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
                    if (obj.EvaluationPoint=== null || obj.EvaluationPoint === 'null' || obj.EvaluationPoint < 0 || obj.EvaluationPoint === '-1') {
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
                SportsId: _sportsID
            };

            var pagination = {};
            var getEvaluationAll = function () {
                $scope.moreVal = false;
                $scope.moreBack = false;
                // $scope.EvaluationResultlist = [];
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
                API.get("/Invitation/GetMyOrganizationsAddressList", { ShowLoader: true }).then(function (result) {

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

                                console.log(weather);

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

                for (var i = 0; i <= $scope.OrgListData.length; i++) {
                    if ($scope.OrgListData[i].Id === orgid) {
                        $scope.Organization = $scope.OrgListData[i].Value;
                        $scope.OrgId = $scope.OrgListData[i].Id;
                        $.simpleWeather({
                            zipcode: '',
                            woeid: '2487956', //2357536
                            location: $scope.OrgListData[i].City,
                            unit: 'f',
                            success: function (weather) {

                                html = '<h2> <i class="icon-' + weather.code + '"></i>' + weather.temp + '&deg;' + weather.units.temp + '</h2>';
                                html += '<ul><li>' + weather.city + ', ' + weather.region + '</li>';
                                html += '<li class="currently">' + weather.currently + '</li>';
                                html += '<li>' + weather.alt.temp + '&deg;C</li></ul>';


                                $("#weather1").html(html);
                            },
                            error: function (error) {
                                $("#weather1").html('<p>' + error + '</p>');
                            }
                        });
                    }
                }
            }

            $scope.next = function () {

                //console.log(filterModel.PageNumber);
                //console.log(pagination.TotalPages);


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
                    console.log(videlem);
                    $("#pcProfileVideo").append(videlem);
                } else {
                    $scope.isVideoNotFound = true;
                }
            };

            ///player video section
            $scope.VideoSlider = function () {
                $scope.$broadcast('openVideoUploadSlider', {}, $scope.getVideoUrlList);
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
                API.get(gameStatsForPlayerUrl + _userId + '/' + 0).then(function (data) {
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

                API.get(teamStatsForPlayerUrl + seasonTeamId + '/' + _userId, { ShowLoader: true }).then(function (data) {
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
            for (var i = 2015; i <= new Date().getFullYear() ; i++) {
                $scope.yearList.push({ Id: i, Value: i })
            }

            $scope._KPMReportParam = {
                KpmId: '',
                Year: (new Date()).getFullYear(),
                Month: '',
                UserId: _userId,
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
                OwnerUserId: _userId,
                Organization: null,
                SportsId: _sportsID
            };
            $scope.isMeasurementType = false;
            var GetKpmList = function () {

                API.getWithParams('/KPM/GetKpm/', filterOptions).then(function (data) {
                    //var defaultKPM = {
                    //    KpmId: -1,
                    //    KpmName: "Select Type",
                    //};
                    $scope.lookUpKPMList = data.Data.Kpm;
                    // $scope.lookUpKPMList.unshift(defaultKPM);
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

                            if ($scope._kpmReportData && $scope._kpmReportData.MeasurementTypes.length > 0) {
                                $scope.lookUpMeasurmentTypeList = $scope._kpmReportData.MeasurementTypes;
                                $scope._KPMReportParam.MtId = $scope.lookUpMeasurmentTypeList[0].MeasurementNumber;
                                $scope.displayMeasurmentTypeValue();
                            } else {
                                $scope.lookUpMeasurmentTypeList = [];
                                $scope.currentUnit = '';
                            }
                            /*$scope._kpmReportData = {
                                "PlayerName": "Michael Jordan",
                                "ActivityName": "Ab Crunches With Ball",
                                "MeasurementUnitId1": 10,
                                "MeasurementUnitId2": null,
                                "MeasurementUnitId3": null,
                                "UnitName1": "lbs",
                                "UnitName2": null,
                                "UnitName3": null,
                                "Measurements": [{
                                    "MeasuredValue1": 4.00,
                                    "MeasuredValue2": 3,
                                    "MeasuredValue3": 0.00,
                                    "Reps": 5,
                                    "MeasuredDate": "2016-05-20T04:44:00.760Z",
                                    "DisplayDateTimeFormate": "5/20"
                                }]
                            };*/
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
            }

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
                    dataArray.push(item['MeasuredValue' + $scope._KPMReportParam.MtId]);
                    categoriesArray.push(item.DisplayDateTimeFormate);
                });

                $scope.categoriesArray = categoriesArray;

                var model = { name: "Measured Date", data: dataArray };
                $scope.seriesArrayMeasuredValueDisplay.push(model);
                $scope.currentUnit = global.getMatchedPropertyByProperty($scope._kpmReportData.MeasurementTypes, "MeasurementNumber", $scope._KPMReportParam.MtId, "Unit");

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

                API.get("/Library/GetMyProfileVideos/" + _sportsID).then(function (data) {

                    $scope.listOfURL = data['Data'];

                    $scope.videoListWithThumb = data['Data'];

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
                    };

                    if ($scope.videoListWithThumb && $scope.videoListWithThumb.length > 0)
                    {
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
            }; $scope.getVideoUrlList();

            $scope.listOfImages = [];
            $scope.getProfileImagesList = function () {
                $scope.listOfImages = [];
                API.get('/Library/GetUserProfileImages/' + _sportsID).then(function (data) {
                    $scope.listOfImages = data.Data;
                    if ($scope.listOfImages && $scope.listOfImages.length > 0) {
                        //$scope.imgPath = $scope.listOfImages[0].FilePath;
                    }
                })
            };
            //Image Upload

            $scope.uploadImage = function () {
                $scope.$broadcast('uploadImageSlider', {}, $scope.getProfileImagesList);
            };

        

            ////$scope.getProfileImagesList();

            $scope.openImagePlaySlider = function (item, index) {

                $scope.$broadcast('PreviewProfileImages', { UserId: _userId, Index: index });

            };

            $scope.openVideoPlaySlider = function (item, index) {
                //  var Item={};
                $scope.$broadcast('playProfileVideo', { Item: item, Index: index });
            };

            /*Show popup if email is not verified after login*/
            global.showEmailVerifyAlert();

            //load section separately
            $scope.loadImageSection = function () {
                $scope.getProfileImagesList();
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
                gutterVal = parseInt(remainder / noOfDiv),
                $('.video-div').css({ 'margin-left': parseInt(gutterVal / 2) - 2, 'margin-right': parseInt(gutterVal / 2) - 1 });
            };

            $(window).resize(function () {
                setTimeout(function () {
                    widthAdjuster();
                }, 500);
            });
        }]);
})();