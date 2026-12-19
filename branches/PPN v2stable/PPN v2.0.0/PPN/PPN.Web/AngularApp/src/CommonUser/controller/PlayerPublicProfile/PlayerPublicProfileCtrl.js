
(function (module) {

    module.controller('PlayerPublicProfileCtrl', ['$scope', 'API', 'FileReaderJS', '$upload', 'inform', 'blockUI', '$timeout', '$window', '$location', '$rootScope', '$compile', '$http',
        function ($scope, API, FileReaderJS, $upload, inform, blockUI, $timeout, $window, $location, $rootScope, $compile, $http, ) {

            $scope.isAdminShowData = false;
            var localStorageUserId = 0;
            var UserId = 0;
            var _orgId = 0;
            var _orgSeasonId = 0;
            var _sportsID = 0;
            $scope.DocTypeId = '';
            $scope.isCoach = false;
            $scope.currentPlayerId = '';
            $scope.HeightFeet = '';
            $scope.cropped = { ImgCoach: '' };
            $scope._userInfo = {};
            $scope.isEvaluation = false;
            $scope.EvaluationResultlist = [];
            $scope.ListOfGuardians = [];
            $scope.isVideo = false;

            $scope._isShowTopTenUniversity = false;

            var downloadBlockUI = blockUI.instances.get('downloadBlockUI');

            $scope.DocumentList = [];
            function callkendoPanelBar() {
                setTimeout(function () {
                    $("#panelbar").kendoPanelBar();
                }, 1000);
            }; callkendoPanelBar();

            if (localStorage._OrgId > 0 && localStorage._OrgId != undefined) {
                _orgId = localStorage._OrgId;
            }
            if (localStorage._UserId > 0 && localStorage._UserId != undefined) {
                localStorageUserId = localStorage._UserId;
            }

            if (localStorage._OrgSeasonId && localStorage._OrgSeasonId !== '0') {
                _orgSeasonId = localStorage._OrgSeasonId;
            }

            $scope.userInfoP = {
                HeightFeet: ''
            };

            $scope.isPlayer = false;
            $scope._sportsName = '';
            if (localStorage._UserType === 'Coach') {
                $scope.isCoach = true;
                if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                    _sportsID = parseInt(localStorage._OrgSportsId);
                    $scope._sportsName = localStorage._OrgSportsName;
                }
            }
            else if (localStorage._UserType === 'Player') {
                $scope.isPlayer = true;
                if (localStorage._SelectedSportsId && localStorage._SelectedSportsId !== '0') {
                    _sportsID = localStorage._SelectedSportsId;
                    $scope._sportsName = localStorage._SelectedSportsName.toLowerCase();
                }
			}

			var _isParent = false;
			if ($scope._userType === "Parent") {
				_isParent = true;
				_selectedChildUserId = localStorageService.getSelectdChildUserId();
				_selectdSportsId = localStorage._SelectedSportsId;
			}

            var teamStatsForPlayerUrl = "", gameStatsForPlayerUrl = "";
            var setStatsUrl = function () {
                if ($scope._sportsName === 'baseball') {
                    teamStatsForPlayerUrl = "/gamemanagement/PlayerProfileBaseballStat/";
                    gameStatsForPlayerUrl = "/gamemanagement/PlayerProfileBaseballStatByTeam/";
                }
                else if ($scope._sportsName === 'soccer') {
                    teamStatsForPlayerUrl = "/gamemanagement/PlayerProfileSoccerStat/";
                    gameStatsForPlayerUrl = "/gamemanagement/PlayerProfileSoccerStatByTeam/";
                }
                else {
                    teamStatsForPlayerUrl = "";
                    gameStatsForPlayerUrl = "";
                }
            };
            setStatsUrl();

            var getUserInfo = function (userId) {
                var getModel = {};
                getModel.UserId = userId;
                getModel.OrgId = _orgId;
                getModel.SportsId = _sportsID;
                getModel.UserTimezone = global.userTimezoneOffset;

                API.getWithParams("/Profile/PlayerPublicProfile", getModel, { ShowLoader: true }).then(function (data) {
                    data = data.Data;
                    $scope.isDateofBirth = true;
                    if (data.BirthDate && data.BirthDate != 'NULL' && data.BirthDate != 'Null' && data.BirthDate != 'null') {
                        $scope.isDateofBirth = true;
                    } else {
                        $scope.isDateofBirth = false;
                    }

                    setUserInfoPlayer(data);
                    //  PlayerStatsData();
                    if (localStorage._UserType !== 'Player') {
                        // getEvaluationAll();
                    }

                    $scope._isShowTopTenUniversity = global.isShowTopTenUniversity();

                });
            };

            $scope.getTeamStatusData = function () {
                PlayerStatsData();
            };

            $scope.evaluationFirstload = function () {

                if (localStorage._UserType !== 'Player') {
                    getEvaluationAll();
                }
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
                    if ($scope._userInfo.UserUnavailable.InjuryStatusName == 'Available') {
                        $scope.ReturnEndDate = '';
                    }


                }
            };

            // event callback
            var callback = function (result) {
                getUserInfo(UserId);
            };

            $scope.AvailableChange = function () {
                var UserUnavailableModel = {};
                angular.copy($scope._userInfo.UserUnavailable, UserUnavailableModel);
                UserUnavailableModel.UserId = UserId;
                $scope.$broadcast('sliderOpenCoachChangePlayerAvailableStatus', UserUnavailableModel, callback);
            };

            var setUserInfoPlayer = function (result) {
                var data = result;
                if (data != null && data != undefined) {
                    if (data.UserProfileImage !== "") {
                        $scope.UserProfileImage = data.UserProfileImage + "?d=" + new Date();
                    }
                    else {
                        $scope.UserProfileImage = baseURL + '/Content/images/dummy-profile-img.png';;
                    }
                    $scope._userInfo = data;
                    $scope.ListOfGuardians = [];
                    if (data.Guardian && data.Guardian.length > 0) {
                        $scope.ListOfGuardians = data.Guardian;
                    }
                    if ($scope._userInfo.IsAdmin) {
                        $scope.isAdminShowData = $scope._userInfo.IsAdmin;
                    } else {
                        $scope.isAdminShowData = false;
                    }
                    $scope._userInfo.DateOfBirth = moment($scope._userInfo.BirthDate).format('MMM DD , YYYY');
                    if ($scope._userInfo.Age != 0 && $scope._userInfo.Age != null) {
                        $scope._userInfo.Age = $scope._userInfo.Age;
                    }
                    else {
                        $scope._userInfo.Age = '';
                    };

                    StatusSwitch();
                }
            }

            $scope.evaluationResult = {};
            $scope.knobOptions = {
                readOnly: true,
                width: 45,
                height: 45,
                thickness: .1
            }

            $scope._activityDetail = { TotalScore: 0, AverageScore: 0 };
            $scope.evalGroupActivities = [];

            var setActivityGroupwise = function () {
                $scope.evalGroupActivities = [];
                angular.forEach($scope._activityDetail.EvaluationGroups, function (obj) {
                    var list = global.getMatchedListByProperty($scope._activityDetail.Activities, 'EvaluationGroup', obj.Value);
                    $scope.evalGroupActivities.push(list);
                });
                //$('#activityModal').modal('show');
                //slideOn('#performanceCenter', '.tabForOffset');
                global.slideModalShow('#performanceCenter', '.page-header', 'S');

            };

            $scope.ShowDocumentBeforeDownload = function (item) {
                //$scope.SelectedImage = item.DocumentPath;
                $scope.documentDetails = item;
                if (item.FileType != 'image/jpeg') {
                    $scope.documentDetails.DocumentPath = $scope.documentDetails.ThumbImagePath;
                }
                global.slideModalShow('#uploadPreviewSlider', '.page-header', 'M');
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
					if ($scope.isCoach) {
						apiUrl = '/Library/DeleteLibraryFiles?id=' + item.UserLibraryId + '&orgId=' + _orgId;
					} else {
						apiUrl = '/Library/DeleteLibraryFiles?id=' + item.UserLibraryId;
					}

					if (_isParent) {
						apiUrl = '/Library/DeleteLibraryFiles?id=' + item.UserLibraryId + '&userId=' + _selectedChildUserId;
					}

					API.delete(apiUrl).then(function () {
						$scope.getProfileImagesListByUserId(item.UserId);
					});
				}
			};

			$scope.$on('eventEmitedNameImageEdit', function (event, data) {
				$scope.getProfileImagesListByUserId(data);
			});


            $scope.getActivityDetailByTab = function (actGroupId) {
                API.get('/Scheduler/GetPlayerEvaluationInfo/' + $scope.EvaluationResult.TryoutId + '/' + actGroupId, { ShowLoader: true }).then(function (data) {
                    if (!isNaN(data.Data['TotalScore'])) {
                        data.Data['TotalScore'] = Math.round(data.Data['TotalScore'] * 100) / 100;
                    }

                    if (!isNaN(data['AverageScore'])) {
                        data.Data['AverageScore'] = Math.round(data.Data['AverageScore'] * 100) / 100;
                    }

                    $scope._activityDetail = data;
                   
                    if ($scope._activityDetail.EvaluationGroups.length > 0) {
                        setActivityGroupwise();
                    }
                    else {
                        $('#activityModal').modal('show');
                    }
                });
            };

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
                        global.slideModalShow('#performanceCenter', '.page-header', 'S');
                    }
                });

            };

            $scope.calculateEvaluation = function () {
                var total = 0;
                var totalLength = $scope._activityDetail.Activities.length;
                angular.forEach($scope._activityDetail.Activities, function (obj, key) {
                    if (obj.EvaluationPoint === null || obj.EvaluationPoint === 'null' || obj.EvaluationPoint === 0 || obj.EvaluationPoint === '0') {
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
                    if (obj.EvaluationPoint === null || obj.EvaluationPoint === 'null' || obj.EvaluationPoint < 0 || obj.EvaluationPoint === '-1') {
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
            // $scope.isEvaluation = false;
            var filterModel = {
                UserTimezone: global.userTimezoneOffset,
                UserName: '',
                PageNumber: 1,
                PageSize: 5,
                ShowAll: 0,
                SportsId: 0
            };

            var pagination = {};
            var getEvaluationAll = function () {
                $scope.moreVal = false;
                $scope.moreBack = false;
                filterModel.SportsId = _sportsID;
                filterModel.UserId = UserId;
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
                            data[i].StartDate = moment(data[i].StartDate).format('MMM DD , YYYY');
                        }

                        $scope.EvaluationResultlist = data;

                        //for (var i = 0; i < data.length; i++) {
                        //    $scope.EvaluationResultlist.push(data[i]);
                        //}

                        if ($scope.EvaluationResultlist && $scope.EvaluationResultlist.length > 0) {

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
                        }

                        if ($scope.EvaluationResultlist && $scope.EvaluationResultlist.length > 0) {
                            var firstEvaluation = $scope.EvaluationResultlist[0].TryoutId;
                            $scope._getEvaluation(firstEvaluation);
                        }

                    }

                });

            }; //getEvaluationAll();

            $scope._getEvaluation = function (value) {

                $scope.tryoutId = value;
                if ($scope.EvaluationResultlist && $scope.EvaluationResultlist.length > 0) {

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
                }

            };

            $scope.next = function () {
                if (filterModel.PageNumber < pagination.TotalPages) {
                    filterModel.PageNumber++;
                    getEvaluationAll();
                }
            };
            $scope.prev = function () {
                if (filterModel.PageNumber > 1) {
                    filterModel.PageNumber--;
                    getEvaluationAll();
                }
            };

            $rootScope.getPlayerPublicProfile = function (userId) {
                if (localStorage._UserType === 'Parent')
                    return;
                $scope._userInfo = {};
                UserId = '';
                $scope.EvaluationResultlist = [];
                $scope.isEvaluation = false;
                UserId = userId;
                $scope.currentPlayerId = userId;

                var commonBlock = blockUI.instances.get('commonBlockUI');
                commonBlock.start('Requesting..');

                getUserInfo(userId);
                getVideoCategory();

                global.slideModalShow('#PlayerPublicProfile', '.page-header');
                $scope.getVideoUrlListByUserId($scope.currentPlayerId);

                $scope.getProfileImagesListByUserId($scope.currentPlayerId);
                $timeout(function () {
                    $('.pppTab').removeClass('current2');
                    $('.videoInformationTab').addClass('current2');
                    $('.pppPanel').css({ 'display': 'none' });
                    $('.videoInformation').css({ 'display': 'block' });
                    commonBlock.stop();
                }, 1000);
            };

            var getUserDocuments = function () {
                $scope.DocumentList = [];
                API.get('/Organization/GetOrgPlayerDocsByUserIdAndOrgId/' + $scope.currentPlayerId + '/' + _orgId).then(function (data) {
                    if (data !== null) {
                        $scope.DocumentList = data;
                    }
                });
            };
            $scope.getPlayerDocument = function () {
                getUserDocuments();
            };

            $scope.UpdateCreditCard = function () {
                global.slideModalShow('#creditCardCaptureSlider', '.page-header', 'S');
            };

            $scope.deleteDoc = function (docTypeId) {
                if (confirm('Do you want to delete?')) {
                    //API.delete("/Profile/DelUserDocumentByCoach/" + docTypeId + '/' + UserId + '/' + _orgId).then(function (data) {
                    //	getUserDocuments();
                    //});

                    API.delete("/Profile/DelUserDocumentByORG/" + docTypeId + '/' + UserId + '/' + _orgId).then(function (data) {
                        getUserDocuments();
                    });
                }
            };

            $scope.ShowDocumentBeforeDownload = function (item) {
                //$scope.SelectedImage = item.DocumentPath;
                $scope.documentDetails = item;
                if (item.FileType != 'image/jpeg') {
                    $scope.documentDetails.DocumentPath = $scope.documentDetails.ThumbImagePath;
                };
                global.slideModalShow('#uploadPreviewSlider', '.page-header', 'M');
            };



            var getPlayerPublicProfile = function (userId) {
                UserId = '';
                $scope.EvaluationResultlist = [];
                $scope.isEvaluation = false;
                UserId = userId;
                $scope.currentPlayerId = userId;
                var commonBlock = blockUI.instances.get('commonBlockUI');
                commonBlock.start('Requesting..');
                getUserInfo(userId);
                global.slideModalShow('#PlayerPublicProfile', '.page-header');

                $scope.getVideoUrlListByUserId($scope.currentPlayerId);
                $scope.getProfileImagesListByUserId($scope.currentPlayerId);

                $timeout(function () {
                    $('.pppTab').removeClass('current2');
                    $('.videoInformationTab').addClass('current2');
                    $('.pppPanel').css({ 'display': 'none' });
                    $('.videoInformation').css({ 'display': 'block' });
                    commonBlock.stop();
                }, 1000);
            };

            $scope.$on('playerPublicProfile', function (evt, data) {
                getPlayerPublicProfile(data.UserId);
            });

            $scope.getAcademicInfo = function () {
                //broadcast for call method for AcademicInformation 
                $scope.$broadcast('callPPPAcademicInformationCtrlFun', {});
            };

            var _tempVideoPath = "";
            $scope.loadVideo = function () {
                $(".videoPreview").html('');
                if ($scope._userInfo.HasProfileVideoPath !== null && $scope._userInfo.HasProfileVideoPath === true) {
                    $scope.isVideo = false;
                    _tempVideoPath = apiURL + "/Profile/GetPlayerVideo/" + UserId + "?access_token=" + localStorage._Token;
                    var videlem = document.createElement("video");
                    videlem.controls = "true";
                    var sourceMP4 = document.createElement("source");
                    sourceMP4.type = "video/mp4";
                    sourceMP4.src = _tempVideoPath;
                    videlem.appendChild(sourceMP4);
                    $(".videoPreview").append(videlem);
                }
                else {
                    $scope.isVideo = true;
                }
            };

            ///player video section
            $scope.VideoSlider = function () {
                $scope.$broadcast('playProfileVideoByUserId', { UserId: UserId });
            };

            $scope._videoUploadSlider = function () {
                $scope.$broadcast('openVideoUploadSliderByCoach', { UserId: UserId }, $scope.getVideoUrlListByUserId);
            };

            $scope.uploadImage = function () {
                $scope.$broadcast('uploadImageSliderFromCoach', { UserId: UserId }, $scope.getProfileImagesListByUserId);
            };
            //Document Upload

            $scope.$on('eventEmitedName', function (event, data) {
                getUserDocuments();
            });

            $scope.docUpload = function () {
                $scope.$broadcast('uploadDocumentSliderFromCoach', { UserId: UserId });
            };

            $scope.openVideoPlaySlider = function (item, index) {
                $scope.$broadcast('playProfileVideoByUserId', { UserId: UserId, PlayIndex: index, VideoCategoryId: $scope.videoCategory.CategoryId});
            };

            $scope.openImagePreviewSlider = function (item, index) {
                $scope.$broadcast('PreviewProfileImages', { UserId: UserId, Index: index });
            };

            $scope.PlayProfileVideoCloseBtn = function () {
                $("#videoPreview").html('');
                global.slideModalShow('#PlayProfileVideo', '.page-header', 'S');
                $('#PlayProfileVideo.popupSlide').removeAttr('size');
            };

            $scope.PlayProfileVideoCompExp = function () {
                global.slideModalMinMax('#PlayProfileVideo', '.page-header', 'S');
            }
            //popupSlideClose and 

            $scope.performanceCenterCloseBtn = function () {
                global.slideModalShow('#performanceCenter', '.page-header', 'S');
                $('#performanceCenter.popupSlide').removeAttr('size');
            };

            $scope.performanceCenterCompExp = function () {

                global.slideModalMinMax('#performanceCenter', '.page-header', 'S');

            };

            $scope.PlayerPublicProfileCloseBtn = function () {
                //slideOn('#performanceCenter', '.page-header');

                global.slideModalShow('#PlayerPublicProfile', '.page-header');

            };

            $scope.PlayerPublicProfileCompExp = function () {
                //slideExpand('#performanceCenter', '.page-header');
                global.slideModalMinMax('#PlayerPublicProfile', '.page-header');

            };

            $scope.GameStatFieldList = [];
            //Player Game Stats Data
            var PlayerStatsData = function () {
                $scope.GameStatFieldList = [];
                if (!teamStatsForPlayerUrl) {
                    return;
                }

                API.get(teamStatsForPlayerUrl + UserId + '/' + _orgSeasonId).then(function (data) {
                    if (data.Data.length > 0) {
                        $scope.GameStatFieldList = data.Data;
                    }
                });
            };

            $scope.GetDetailsOfGameStats = function (seasonTeamId, TeamName) {
                if (!gameStatsForPlayerUrl) {
                    return;
                }
                $scope.SelectedTeamName = TeamName;

                API.get(gameStatsForPlayerUrl + seasonTeamId + '/' + UserId, { ShowLoader: true }).then(function (data) {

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

            //End Player Game Stats Data

            //KPM
            $scope.loadKpmSection = function () {
                $scope._KPMReportParam.UserId = UserId;
                GetKpmList();
            }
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
                UserId: UserId,
                MtId: 0
            }

            $scope._selectedKpmType = "";

            //filter lookUpKPMLit

            //$scope.isMeasurementType = false;
            //var GetKpmList = function () {
            //	var filterOptions = {
            //		orgId: _orgId,
            //		userId: UserId
            //	};

            //	API.getWithParams('/KPM/GetAssignedOrgKpm/', filterOptions).then(function (data) {
            //		$scope.lookUpKPMList = data.Data;
            //		$scope._KPMReportParam.Year = (new Date()).getFullYear();
            //		$scope._KPMReportParam.Month = $scope.monthList[0].Id;
            //		$scope._KPMReportParam.KpmId = ($scope.lookUpKPMList.length > 0) ? $scope.lookUpKPMList[0].KpmId : '';

            //		var lookUpName = global.getMatchedPropertyByProperty($scope.lookUpKPMList, "KpmId", $scope._KPMReportParam.KpmId, "LookUpName");

            //		$scope._selectedKpmType = lookUpName;
            //		$scope.checkBiomegtricKpmList = false;

            //		if (lookUpName == "biometrics") {
            //			$scope._selectedKpmType = "biometrics";
            //			$scope.checkBiomegtricKpmList = true;
            //			getBiometricsKpmReport();
            //			chartOptionsForBiometric();
            //		}
            //		else if (lookUpName === "exercise" || lookUpName === "drill") {
            //			$scope._selectedKpmType = "activity";
            //			getActivityKpmReport();
            //		}
            //	});
            //};


            //filter lookUpKPMLit

            $scope.isMeasurementType = false;
            var GetKpmList = function () {
                var filterOptions = {
                    Page: 1,
                    PageSize: 100,
                    Direction: '',
                    Field: '',
                    SearchText: "",
                    OwnerOrganizationId: _orgId,
                    SportsId: _sportsID,
                    UserId: UserId
                };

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

                            if ($scope._kpmReportData && ($scope._kpmReportData.MeasurementTypeName1 || $scope._kpmReportData.MeasurementTypeName2 || $scope._kpmReportData.MeasurementTypeName3)) {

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
            }

            $scope.SelectChartType = function (chartType) {
                chartOptionsForActivity();
                var chart = $("#kpmChart").data("kendoChart");
                $scope.chartType = chartType;
                //chart.options.series[0].type = '';
                chart.options.series[0].type = chartType;
                chart.refresh();
            };

            //$scope.displayMeasurmentTypeValue = function () {
            //	$scope.seriesArrayMeasuredValueDisplay = [];
            //	var dataArray = [];
            //	var categoriesArray = [];
            //	$scope.categoriesArray = [];

            //	angular.forEach($scope._kpmReportData.Measurements, function (item, index) {
            //		dataArray.push(item['MeasuredValue' + $scope._KPMReportParam.MtId]);
            //		categoriesArray.push(item.DisplayDateTimeFormate);
            //	});

            //	$scope.categoriesArray = categoriesArray;

            //	var model = { name: "Measured Date", data: dataArray };
            //	$scope.seriesArrayMeasuredValueDisplay.push(model);
            //	$scope.currentUnit = global.getMatchedPropertyByProperty($scope._kpmReportData.MeasurementTypes, "MeasurementNumber", $scope._KPMReportParam.MtId, "Unit");

            //	chartOptionsForActivity();
            //         };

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


            //End KPM

            global.sliderResize();

            /////Edit Public profile from public
            $scope.editPlyerProfileFromPublicProfile = function () {
                //alert("dsadas");
                $scope.UserProfileImage2 = $scope.UserProfileImage;
                global.slideModalShow('#EditPlayerInfoFPPSlider', '.page-header', 'L');
                $timeout(function () {
                    var panelbar = $("#panelbar").data("kendoPanelBar");
                    panelbar.collapse($("li", panelbar.element));
                });
            };

            $scope.EditPlayerInfoFPPSliderCloseBtn = function () {
                global.slideModalShow('#EditPlayerInfoFPPSlider', '.page-header', 'L');
                $('#EditPlayerInfoFPPSlider.popupSlide').attr('size', '');
            };

            $scope.EditPlayerInfoFPPSliderCompExp = function () {
                global.slideModalMinMax('#EditPlayerInfoFPPSlider', '.page-header', 'L');
            };

            //Video tab
            $scope.videoCategory = {
                CategoryId: 0,
                VideoCategoryList: [],
                Pagination: {},
                SearchText:''
            };
            var getVideoCategory = function () {
                var sendToObj = {};
                sendToObj.OrgId = _orgId;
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
            };

            $scope._videoCategoryChange = function () {
                $scope.getVideoUrlListByUserId(UserId);
            };

            $scope.videoListWithThumb = [];
            //$scope.getVideoUrlListByUserId = function (userId) {
            //    $scope.listOfURL = [];
            //    API.get("/Library/GetUserProfileVideos/" + userId + '/' + _sportsID).then(function (data) {
            //        $scope.listOfURL = data['Data'];
            //        $scope.videoListWithThumb = data['Data'];
            //        function set2(yurl, index) {
            //            if (yurl && yurl.indexOf('youtube.com') > -1) {
            //                var name = '';
            //                var url = '';
            //                name = 'v';
            //                url = yurl;
            //                name = name.replace(/[\[]/, "\\[").replace(/[\]]/, "\\]");
            //                var regex = new RegExp("[\\?&]" + name + "=([^&#]*)");
            //                var results = regex.exec(url);
            //                var thumb = results === null ? "" : decodeURIComponent(results[1].replace(/\+/g, " "));
            //                url = 'http://img.youtube.com/vi/' + thumb + '/default.jpg';
            //                $scope.videoListWithThumb[index].ThumbImg = url;
            //                $scope.$apply();
            //                return url;
            //            }
            //        }
            //        function async(set2, fileUrl, index, callback) {
            //            setTimeout(function () {
            //                var timg = set2(fileUrl, index);
            //                callback(timg);
            //            }, 500);
            //        };

            //        if ($scope.videoListWithThumb && $scope.videoListWithThumb.length > 0) {
            //            for (var i = 0; i < $scope.videoListWithThumb.length; i++) {
            //                async(set2, $scope.videoListWithThumb[i].FileUrl, i, function (timg) {
            //                });
            //            }
            //        }
            //    });
            //};


            $scope.getVideoUrlListByUserId = function (userId) {
                $scope.listOfURL = [];
                var sendToObj = {
                    UserId: userId,
                    OrgId: _orgId,
                    SportsId: _sportsID,
                    PageNumber: 1,
                    PageSize: 12,
                    ShowAll: false,
                    SearchText: $scope.videoCategory.SearchText,
                    FileCategoryId: ($scope.videoCategory.CategoryId == -1 || !$scope.videoCategory.CategoryId) ? 0 : $scope.videoCategory.CategoryId

                };
                API.getWithParams("/Library/GetUserProfileVideosV2", sendToObj).then(function (data) {
                    
                    $scope.listOfURL = data['Data'];
                    $scope.videoListWithThumb = data['Data'];
                    $scope.videoCategory.Pagination = data['Pagination'];

                    function set2(yurl, index) {
                        if (yurl && yurl.indexOf('youtube.com') > -1) {
                            var name = '';
                            var url = '';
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

                    if ($scope.videoListWithThumb && $scope.videoListWithThumb.length > 0) {
                        for (var i = 0; i < $scope.videoListWithThumb.length; i++) {
                            async(set2, $scope.videoListWithThumb[i].FileUrl, i, function (timg) {
                            });
                        }
                    }
                });
			};

			$scope._editVideoDetail = function (currentPlayerId, item) {
				var editVideo = {
					UserId: currentPlayerId,
					UserLibraryId: item.UserLibraryId,
					FileTitle: item.FileTitle,
					Description: item.Description,
					ThumbnailPath: item.ThumbnailPath,
					FileGuid: item.FileGuid,
					IsUrl: item.IsUrl,
					FileType: item.FileType,
					FileUrl: item.FileUrl,
					FileCategoryId: item.FileCategoryId
				};
				$scope.$broadcast('EditVideoSliderFromCoach', editVideo, $scope.getVideoUrlListByUserId);

			};

			$scope.$on('eventEmitedNameVideoEdit', function (event, data) {
				$scope.getVideoUrlListByUserId(data);
			});

			$scope.deleteLibraryFiles = function (currentPlayerId, item) {
				if (confirm('Are you sure want to delete?')) {
					var apiUrl = '';
					if ($scope.isCoach) {
						apiUrl = '/Library/DeleteLibraryFiles?id=' + item.UserLibraryId + '&orgId=' + _orgId;
					} else {
						apiUrl = '/Library/DeleteLibraryFiles?id=' + item.UserLibraryId;
					}

					if (_isParent) {
						apiUrl = '/Library/DeleteLibraryFiles?id=' + item.UserLibraryId + '&userId=' + _selectedChildUserId;
					}
					API.delete(apiUrl).then(function () {
						$scope.getVideoUrlListByUserId(currentPlayerId);
					});
				}
			};


		

            $scope.listOfImages = [];
            $scope.getProfileImagesListByUserId = function (userId) {
                $scope.listOfImages = [];
                API.get('/Library/GetUserProfileImagesByUserId/' + userId + '/' + _sportsID).then(function (data) {
                    $scope.listOfImages = data.Data;
                })
            };

            //open image upload slider
            $scope.openImageUploadSlider = function () {
                $scope.selectedImgCoach = '';
                $scope.cropped.ImgCoach = ' ';
                global.slideModalShow('#uploadProfileImageSlider', '.page-header', 'S');
                $("#fileInputCoach").replaceWith($("#fileInputCoach").val('').clone(true));
                angular.element(document.querySelector("#nameOfSelectedFile")).val("");
                $('nameOfSelectedFile').val(null);
            };

            $scope.uploadProfileImageSliderCompExp = function () {
                global.slideModalMinMax('#uploadProfileImageSlider', '.page-header', 'S');
            };

            $scope.uploadProfileImageSliderCloseBtn = function () {
                global.slideModalShow('#uploadProfileImageSlider', '.page-header');
                $('#uploadProfileImageSlider.popupSlide').attr('size', '');
            };


            $scope.SavePublicProfile = function () {

                if ($scope._userInfo.Weight > 5000) {
                    $scope._userInfo.Weight = 5000;
                }
                if ($scope._userInfo.HeightFeet > 7 || $scope._userInfo.HeightInch > 11) {
                    $scope._userInfo.HeightFeet = 7;
                    $scope._userInfo.HeightInch = 0;
                }
                //if ($scope.HeightFeet != $scope._userInfo.HeightFeet) {
                //    $scope.HeightFeet = $scope._userInfo.HeightFeet;
                //}

                if ($scope.UserProfileImage2.length > 500) {

                    $scope._userInfo.UserProfileImage = $scope.UserProfileImage2.substring($scope.UserProfileImage2.indexOf('base64') + 7);
                }
                else {
                    $scope._userInfo.UserProfileImage = '';
                }

                if ($scope._userInfo.PhoneNumber) {
                    $scope._userInfo.PhoneNumber = global.removeSpecialCharsFromNumber($scope._userInfo.PhoneNumber);
                }

                var PPmodel = {
                    UserId: $scope.currentPlayerId,
                    OrgId: _orgId,
                    HeightFeet: $scope._userInfo.HeightFeet,
                    HeightInch: $scope._userInfo.HeightInch,
                    HighSchoolGraduation: $scope._userInfo.GraduationYear,
                    FirstName: $scope._userInfo.FirstName,
                    LastName: $scope._userInfo.LastName,
                    DateOfBirth: $scope._userInfo.BirthDate,
                    PhoneNumber: $scope._userInfo.PhoneNumber,
                    Weight: $scope._userInfo.Weight,
                    UserProfileImage: $scope._userInfo.UserProfileImage
                };

                API.post("/Profile/SavePublicProfile", JSON.stringify(PPmodel)).then(function (data) {
                    // $scope.HeightFeet == '';
                    getUserInfo(UserId);

                    try {
                        $scope.$parent.callFromChildFun();
                    } catch (e) {
                        console.log(e);
                    }

                });

            };

            $scope.cropped = { ImgCoach: '' };
            $scope.selectedImgCoach = '';
            $scope.UploadImage = function () {
              
                if ($scope.cropped.ImgCoach != '') {
                    $scope.UserProfileImage2 = $scope.cropped.ImgCoach;
                    global.slideModalShow('#uploadProfileImageSlider', '.page-header');
                    $('#uploadProfileImageSlider.popupSlide').attr('size', '');
                }
            }

            $('input[type=file]#fileInputCoach').on('change', function (evt) {
                var file = evt.currentTarget.files[0];
                if (window.FileReader) {
                    var reader = new FileReader();
                    reader.onload = function (evt) {
                        $scope.$apply(function ($scope) {
                            $scope.selectedImgCoach = evt.target.result;
                        });
                    };
                    reader.readAsDataURL(file);
                }
                else {
                    //For safari and lower browsers
                    FileReaderJS.convertToBase64String($upload, file, $scope, 'selectedImgCoach');
                }
            });

            //Message
            $scope.openMessageSlider = function () {
                //$scope.$broadcast("OpenMessageSliderForCoach", { UserId: UserId, Name: $scope._userInfo.FirstName + $scope._userInfo.LastName });
                $scope.$broadcast("OpenMessageSliderFromPublicProfile", { UserId: UserId, Name: $scope._userInfo.FirstName + $scope._userInfo.LastName });
            }

            //previous team
            $scope.PreTeamList = [];
            var GetPreTeamInfoList = function () {
                API.get("/Profile/GetPreviousTeam/" + _sportsID + "/" + $scope.currentPlayerId, false).then(function (data) {
                    if (data && data['Data']) {
                        $scope.PreTeamList = data['Data'];
                    }
                });
            }

            $scope.getPreviousTeam = function () {
                GetPreTeamInfoList();
            };
            //End previous team	

            // download file 
            $scope._downloadUserDoc = function (docId, filename) {
                downloadBlockUI.start('downloading....');
                $http({
                    method: 'GET',
                    cache: false,
                    url: apiURL + '/Organization/DownloadPlayerDoc/' + docId,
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


            //Sports Information
            $scope.sportsInfoList = [];
            var getSportsInfo = function () {
                API.get("/Profile/getsportsinfo/" + _sportsID + "/" + $scope.currentPlayerId).then(function (data) {
                    data = data.Data;
                    if (data.Biography == null) {
                        data.Biography = '';
                    }
                    if (data.DraftYear == 0) {
                        data.DraftYear = '';
                    }
                    $scope.sportsInfoList = [];
                    if (data !== null) {
                        $scope.sportsInfoList.push(data);
                    }
                });
            };

            $scope.getSportsInfo = function () {
                getSportsInfo();
            };

            // End Sports Information

            //Top 10 University
            $scope.GetCollegeList = [];
            var GetChoiseCollegeList = function () {
                API.get("/Profile/GetCollegeChoice/" + $scope.currentPlayerId).then(function (data) {
                    if (data && data['Data']) {
                        $scope.GetCollegeList = data['Data'];
                    }
                });
            };

            $scope.getTop10University = function () {
                GetChoiseCollegeList();
            };
            // End Top 10 University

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


            $scope._yesReplaceCreditCardInfo = function () {
                $scope.$broadcast('callCreditCardCaptureCtrlFun', { PlayerUserId: UserId }, callback);
            };

            $scope._currentPlayerBroadCast = function () {
                if (!$scope._userInfo.HasCreditCard) {
                    $scope.$broadcast('callCreditCardCaptureCtrlFun', { PlayerUserId: UserId }, callback);
                }
            };

        }]);


})(angular.module('PlayerPublicProfileModule', []));