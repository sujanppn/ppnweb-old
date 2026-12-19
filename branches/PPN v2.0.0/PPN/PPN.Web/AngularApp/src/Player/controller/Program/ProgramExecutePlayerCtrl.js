
(function (module) {

    module.controller('ProgramExecutePlayerCtrl', ['$scope', 'API', '$compile', '$location', 'blockUI', '$timeout', '$rootScope', '$http',
        'FileService', 'localStorageService', 'sharedEventDataService', 'dialogService',
        function ($scope, API, $compile, $location, blockUI, $timeout, $rootScope, $http, FileService, localStorageService,
            sharedEventDataService, dialogService) {

            var path = $location.search();
            var userID = localStorageService.userId;
            var eventMetaID = '', tryoutID = '';
            var showAllInvitees = false;

            var initScopeVariables = function () {
                $scope.isProgramExecuteEnabled = false;
                $scope._playerDetail = {};
                $scope._userFullName = localStorageService.myFullName();
                $scope._eventFee = 0;
                $scope._isSingUpRequred = false;
                $scope._evtData = {};
                $scope.currentTab = '';
                $scope._programDetail = {};
                $scope._activityGroupJson = {};
                $scope.scoreSetting = {};
                var d = new Date().toString();
                $scope.localTimezone = d.substring(d.indexOf("("), d.length);
                $scope.currentDate = moment().toISOString();
                $scope.currentActivity = {};
                $scope.activityDescription = "";
                selectedActGroupId = "";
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

            $scope.$on('eventIdForProgramExecute', function (event, data, showAllInviteesFlag, eventDetail) {



               // console.log('herer....');
               // console.log(JSON.stringify(eventDetail));

                initScopeVariables();
                eventMetaID = data.toString();
                userID = localStorageService.userId;

                showAllInvitees = showAllInviteesFlag === true ? true : false;
                getColorCodes();

                var evtDetail = sharedEventDataService.getData();
                if (evtDetail && evtDetail.EventMetaId) {
                    $scope._evtData = evtDetail;
                }
                else {
                    $scope._evtData = eventDetail;
                }
                getPlayerDetail(eventMetaID);
                //getPbTemplateDetail($scope._evtData.ProgramTemplateId);
                getPbTemplateDetail();

                $timeout(function () {
                    global.slideModalShow('#executeProgram', '.page-header', 'F', { "z-index": "10020" });
                }, 999);
            });

            var selectedActGroupId = "";
            //get program template
            var getPbTemplateDetail = function (activityGroupId) {

                var url = "/programbuilder/GetDetailForPlayer/" + eventMetaID + "/true";
                if (_isParent) {
                    url = "/programbuilder/GetDetailForPlayer/" + eventMetaID + "/true" + "/" + _selectedChildUserId;
                }

                API.get(url, { ShowLoader: true }).then(function (data) {
                    $scope._programDetail = data.Data;
                    if ($scope._programDetail.ActivitiesJson.length) {
                        if (selectedActGroupId) {
                            $scope.getActivityTemplateByGroupId(selectedActGroupId);
                        }
                        else {
                            $scope.getActivityTemplateByGroupId($scope._programDetail.ActivitiesJson[0].ActivityGroupId);
                        }
                    }
                });
            }

            //get section & activity list acc to activity group id
            $scope.getActivityTemplateByGroupId = function (actGroupId) {
                $scope._activityGroupJson = {};
                selectedActGroupId = actGroupId;
                if ($scope._programDetail && $scope._programDetail.ActivitiesJson.length) {
                    $scope._activityGroupJson = global.getMatchedPropertyByProperty($scope._programDetail.ActivitiesJson, "ActivityGroupId", actGroupId, null);
                    $(".actGrp").removeClass("current");
                    $("#actGrp" + actGroupId).addClass("current");
                }
            };

            //get activity description
            var getActivityDetail = function (ptActivityId) {
                if (ptActivityId) {
                    //API.get('/activitybuilder/getdetails/' + acitivityId).then(function (data) {
                    API.get('/activitybuilder/ProgramTemplateActivityGetDetails/' + ptActivityId).then(function (data) {
                        data = data.Data;
                        if (data) {
                            $scope.activityDescription = data.Description;
                        }
                    });
                }
            };

            //execute activity
            $scope.executeActivity = function (activity) {

                $scope.currentActivityId = activity.ActivityId;
                $scope.executedActivity = activity;
                getActivityDetail(activity.PBTemplateActivityId);

                $timeout(function () {
                    global.slideModalShow('#executeActivity', '.page-header', 'F');
                }, 499);

                getPlayerDetail(eventMetaID);
                getActivityDataByTryoutId(tryoutID, $scope.currentActivityId, $scope.executedActivity.PBTemplateActivityId);

                getPbTemplateCoachSummary(tryoutID);
            }

            //used for activity data refresh
            var getUserDataByActivityId = function (activityMasterId) {
                getPlayerDetail(eventMetaID);
                getActivityDataByTryoutId(tryoutID, activityMasterId, $scope.executedActivity.PBTemplateActivityId);
            }

            var getPlayerDetail = function (eventMetaId) {

                var url = "";
                url = '/Scheduler/GetPlayerExecuteInfoMV/' + eventMetaId;
                if (_isParent) {
                    url = '/Scheduler/GetPlayerExecuteInfoMV/' + eventMetaId + '/' + _selectedChildUserId;
                }
                API.get(url, { ShowLoader: true }).then(function (data) {
                    data = data.Data;
                    if (data) {
                        data['UserProfileImage'] = data['UserProfileImage'] || (baseURL + '/Content/assets/images/ppn/user.jpg');
                        data['GraduationYear'] = data['GraduationYear'] || 'N/A';
                        data['Weight'] = data['Weight'] ? (data['Weight'] + ' lbs') : 'N/A';
                        data['HeightFeet'] = data['HeightFeet'] || '0 ft.'
                        data['HeightInch'] = data['HeightInch'] || '0 inch.';
                        data['PositionName'] = data['PositionName'] ? '(' + data['PositionName'] + ')' : '';
                        data['SeasonTeamName'] = data['SeasonTeamName'] || 'N/A';
                        if (data['HeightFeet'] === '0 ft.' && data['HeightInch'] === '0 inch.') {
                            data['HeightString'] = 'N/A';
                        }
                        else {
                            data['HeightString'] = data['HeightFeet'] + ' ft. ' + data['HeightInch'] + ' inch.';
                        }

                        tryoutID = data.TryOutId;
                        $scope._playerDetail = data;
                    }
                });
            };

            var getMaxSetOrder = function (arr) {
                if (!arr || !arr.length) {
                    return 0;
                }
                else {
                    return Math.max.apply(Math, arr.map(function (o) { return o.SetOrder; }));
                }
            }

            var getActivityDataByTryoutId = function (tryoutId, activityId, pbTemplateActivityId) {
                var url = "/Scheduler/GetPlayerEvaluationByActivityId/" + tryoutId + '/' + activityId + "/" + pbTemplateActivityId;
                if (_isParent) {
                    url = "/Scheduler/GetPlayerEvaluationByActivityId/" + tryoutId + '/' + activityId + "/" + pbTemplateActivityId + "/" + _selectedChildUserId;
                }
                API.get(url, { ShowLoader: true }).then(function (data) {
                    //current activity data
                    data = data.Data;
                    //if (!data["MeasuredValue"] || data["MeasuredValue"] === '0') {
                    //    data["MeasuredValue"] = "";
                    //}
                    //if (!data["MeasuredValue2"] || data["MeasuredValue2"] === '0') {
                    //    data["MeasuredValue2"] = "";
                    //}
                    //if (!data["MeasuredValue3"] || data["MeasuredValue3"] === '0') {
                    //    data["MeasuredValue3"] = "";
                    //}

                    if (data.UseSet && (data["MeasuredValue"] || data["MeasuredValue2"] || data["MeasuredValue3"])) {
                        $scope.showUpdateLogBtn = true;
                    }
                    else {
                        $scope.showUpdateLogBtn = false;
                    }
                    //console.log(data.ActivitySets);

                    //default
                    data.Sets = getMaxSetOrder(data.ActivitySets);
                    if (!data.Sets) {
                        data.Sets = 1;
                    }
                    else {
                        data.Sets = data.Sets + 1;
                    }
                    data.Reps = 1;
                    //if ($scope.currentActivity.Sets && !$scope.executedActivity.AllowMultiRepsMeasurement) {
                    //    //data.Sets = $scope.currentActivity.Sets + 1;
                    //    data.Reps = $scope.currentActivity.Reps;
                    //}

                    //if ($scope.executedActivity.AllowMultiRepsMeasurement) {
                    //    data.Sets = 1;
                    //    data.Reps = 1;
                    //}
                //console.log($scope.currentActivity);

                    $scope.currentActivity = data;
                });
            }

            var getColorCodes = function () {
                var url = "";
                url = '/OrgSettings/GetPlayerEvaluationScoreSettings/' + eventMetaID;
                if (_isParent) {
                    url = '/OrgSettings/GetPlayerEvaluationScoreSettings/' + eventMetaID + '/' + _selectedChildUserId;
                }
                API.get(url).then(function (data) {
                    var colorList = [{ EvaluationColor: '#000', EvaluationPoint: 0, DisplayText: 'N/A' }];
                    angular.forEach(data['ScoreColorList'], function (obj, key) {
                        colorList.push({ EvaluationColor: obj.EvaluationColor, EvaluationPoint: obj.EvaluationPoint, DisplayText: obj.EvaluationPoint });
                    });
                    data['ScoreColorList'] = colorList;
                    $scope.scoreSetting = data;
                });
            }

            $scope.selectInputText = function (e) {
                setTimeout(function () {
                    $(e.target).select();
                }, 0);
            }

            $scope.executeProgramCloseBtn = function () {
                $scope.searchPlayers = '';
                global.slideModalShow('#executeProgram', '.page-header');
            };

            $scope.executeProgramCompExp = function () {
                var configs = {
                    'z-index': '10020'
                };
                $timeout(function () {
                    global.slideModalMinMax('#executeProgram', '.page-header', '', configs);
                }, 100);
            };

            /*Activity media*/

            $scope.loadVideo = function (videos) {
                if (videos !== null && videos.length > 0) {
                    var _tempVideoPath = apiURL + "/activitybuilder/getvideo/" + videos[0].ActivityFileId + "?access_token=" + localStorage._Token;

                    var videlem = document.createElement("video");
                    videlem.controls = "true";
                    var sourceMP4 = document.createElement("source");
                    sourceMP4.type = "video/mp4";
                    sourceMP4.src = _tempVideoPath;
                    videlem.appendChild(sourceMP4);

                    $("#videoPreview").append(videlem);
                    global.slideModalShow('#programBuilderVideo', '.page-header', 'M');
                }
            }

            $scope.downloadPDF = function (files) {
                if (files !== null && files.length > 0) {
                    FileService.download("/activitybuilder/getfile/" + files[0].ActivityFileId, files[0].FileName);
                }
            }

            $scope.previewImages = function (images) {

                var imgs = [];
                blockUI.start();
                var userId = 0;

                for (var i = 0; i < images.length; i++) {

                    var url = apiURL + "/activitybuilder/getimage/" + images[i].ActivityFileId;
                    if (_isParent) {
                        url = apiURL + "/activitybuilder/getimage/" + images[i].ActivityFileId + "/" + _selectedChildUserId;
                    }
                    $http.get(url).then(function (response) {
                        if (response.status == 200) {
                            imgs.push({ href: "data:image/jpg;base64," + response.data.Data });
                            if (i === images.length) {
                                $.fancybox.open(imgs,
                                {
                                    helpers: {
                                        thumbs: {
                                            width: 75,
                                            height: 50
                                        }
                                    }
                                });
                                blockUI.stop();
                            }
                        }
                    });
                }
            }

            //youtube player
            $scope.openVideoPlayer = function (youtubeURL) {
                if (youtubeURL && youtubeURL.indexOf("youtube.com") > -1) {
                    $rootScope.urlLink(youtubeURL);
                    return;
                } else {
                    window.open(youtubeURL, '_blank');
                    return;
                }
            };

            //Execute activity
            $scope.executeActivityCloseBtn = function () {
                global.slideModalShow('#executeActivity', '.page-header');
            };

            $scope.executeActivityCompExp = function () {
                $timeout(function () {
                    global.slideModalMinMax('#executeActivity', '.page-header');
                }, 100);
            };

            $scope.logActivityData = function (activity) {

                //if (activity.MeasurementUnit === 'Yes/No') {
                //    activity.MeasuredValue = activity.MeasuredValue == true ? 1 : 0;
                //}
                //if (activity.MeasurementUnit2 === 'Yes/No') {
                //    activity.MeasuredValue2 = activity.MeasuredValue2 == true ? 1 : 0;
                //}
                //if (activity.MeasurementUnit3 === 'Yes/No') {
                //    activity.MeasuredValue3 = activity.MeasuredValue3 == true ? 1 : 0;
                //}

                var model = {};
                model.TryoutId = $scope._playerDetail.TryOutId;
                model.PBTemplateActivityId = activity.ActivityId;
                model.MeasuredValue = activity.MeasuredValue;
                model.MeasuredValue2 = activity.MeasuredValue2;
                model.MeasuredValue3 = activity.MeasuredValue3;
                model.Reps = activity.Reps || 1;
                model.Strikes = 0;
                model.Balls = 0;
                model.AccuracyValue = 0;
                model.HasAccuracy = false;
                model.Duration = 0;
                if (activity.UseSet) {
                    model.SetOrder = activity.Sets;
                    model.Overwrite = activity.Overwrite || false;
                }
                if (_isParent) {
                    model.UserId = _selectedChildUserId;
                }

                var config = {
                    ShowLoader: true,
                    HideSuccessMsgForMsgCodes: ["DUP"]
                };


                API.post('/ProgramBuilder/PlayerActivityMeasurementLog', JSON.stringify(model), config).then(function (data) {
                    if (data.MsgCode === 'DUP') {
                        var warningMsg = "";
                        if (data.Message && data.Message.length) {
                            warningMsg = data.Message[0].Value;
                        }
                        else {
                            warningMsg = "You have already logged measurements for give set & rep";
                        }
                        warningMsg += ". Do you want to replace that log?";

                        dialogService.showDialog("Duplicate Warning", warningMsg).then(function () {
                            activity.Overwrite = true;
                            $scope.logActivityData(activity);
                        }, function () {
                            //if (activity.UseSet) {
                            //    activity.MeasuredValue = '';
                            //    activity.MeasuredValue2 = '';
                            //    activity.MeasuredValue3 = '';
                            //}
                        });
                    }
                    else {
                        getUserDataByActivityId(activity.ActivityMasterId);
                        if (activity.UseSet) {
                            //activity.MeasuredValue = '';
                            //activity.MeasuredValue2 = '';
                            //activity.MeasuredValue3 = '';
                            //activity.Reps = 1;
                            //activity.Sets = 1;
                        }
                    }
                });
            };

            //skip, complete
            $scope._markAsComplete = function (isComplete) {
                if (!tryoutID || tryoutID === '0') {
                    return;
                }
                var txtComplete = isComplete ? "Do you want to complete this program?" : "Do you want to undo complete?";

                dialogService.showDialog("Confirmation", txtComplete).then(function () {
                    var url = '/Scheduler/SetEvaluationComplete/' + tryoutID + '/' + isComplete;
                    if (_isParent) {
                        url = '/Scheduler/SetEvaluationComplete/' + tryoutID + '/' + isComplete + '/' + _selectedChildUserId;
                    }
                    API.post(url, { ShowLoader: true }).then(function (res) {
                        getPbTemplateDetail();
                    });
                });
            };

            $scope._skipCurrentActivity = function (pbTemplateActivityId, activityId, fromList) {
                pbTemplateActivityId = pbTemplateActivityId || $scope.executedActivity.PBTemplateActivityId;
                activityId = activityId || $scope.currentActivityId;
                var url = '/Scheduler/SetActivitySkip/' + tryoutID + '/' + pbTemplateActivityId + '/' + true;

                if (_isParent) {
                    var url = '/Scheduler/SetActivitySkip/' + tryoutID + '/' + pbTemplateActivityId + '/' + true + '/' + _selectedChildUserId;
                }

                API.post(url).then(function (data) {
                    if (!fromList) {
                        getActivityDataByTryoutId(tryoutID, activityId, pbTemplateActivityId);
                    }
                    getPbTemplateDetail();
                });
            };

            $scope._undoSkippedCurrentActivity = function (pbTemplateActivityId, activityId, fromList) {
                pbTemplateActivityId = pbTemplateActivityId || $scope.executedActivity.PBTemplateActivityId;
                activityId = activityId || $scope.currentActivityId;

                var url = '/Scheduler/SetActivitySkip/' + tryoutID + '/' + pbTemplateActivityId + '/' + false;
                if (_isParent) {
                    url = '/Scheduler/SetActivitySkip/' + tryoutID + '/' + pbTemplateActivityId + '/' + false + '/' + _selectedChildUserId;
                }

                API.post(url).then(function (data) {
                    if (!fromList) {
                        getActivityDataByTryoutId(tryoutID, activityId, pbTemplateActivityId);
                    }
                    getPbTemplateDetail();
                });
            };

            $scope._setAsIncompleteCurrentActivity = function (pbTemplateActivityId, activityId, fromList) {
                pbTemplateActivityId = pbTemplateActivityId || $scope.executedActivity.PBTemplateActivityId;
                activityId = activityId || $scope.currentActivityId;
                var url = '/Scheduler/PlayerActivitySetAsComplete/' + tryoutID + '/' + pbTemplateActivityId + '/' + false;
                if (_isParent) {
                    url = '/Scheduler/PlayerActivitySetAsComplete/' + tryoutID + '/' + pbTemplateActivityId + '/' + false + '/' + _selectedChildUserId;
                }
                API.post(url).then(function (data) {
                    if (!fromList) {
                        getActivityDataByTryoutId(tryoutID, activityId, pbTemplateActivityId);
                    }
                    getPbTemplateDetail();
                });
            };

            $scope._setAsCompleteCurrentActivity = function (pbTemplateActivityId, activityId, fromList) {
                pbTemplateActivityId = pbTemplateActivityId || $scope.executedActivity.PBTemplateActivityId;
                activityId = activityId || $scope.currentActivityId;
                var url = '/Scheduler/PlayerActivitySetAsComplete/' + tryoutID + '/' + pbTemplateActivityId + '/' + true;
                if (_isParent) {
                    url = '/Scheduler/PlayerActivitySetAsComplete/' + tryoutID + '/' + pbTemplateActivityId + '/' + true + '/' + _selectedChildUserId;
                }
                API.post(url).then(function (data) {
                    if (!fromList) {
                        getActivityDataByTryoutId(tryoutID, activityId, pbTemplateActivityId);
                    }
                    getPbTemplateDetail();
				});
            };

            var setStartDateAndEndDate = function () {
                var date = new Date();
                $scope.month = date.getMonth() + 1;
                $scope.year = date.getFullYear();
                var lastDay = new Date(parseInt($scope.year), parseInt($scope.month), 0);
                $scope._startDate = 01 + '/' + 01 + '/' + ($scope.year - 1);
                $scope._endDate = moment(lastDay.toString()).format('MM/DD/YYYY');
            };

            function dmyOrdA(a, b) { return myDate(a) - myDate(b); };
            function dmyOrdD(a, b) { return myDate(b) - myDate(a); };
            function myDate(s) { var a = s.split(/-|\//); return new Date(a[2], a[1] - 1, a[0]); };

            $scope.getLogDataByDate = function (date) {
                try {
                    return global.getMatchedListByProperty($scope._pastLogList, 'EventStartDate', date);
                    //return global.getMatchedListByProperty($scope._pastLogList, 'ActivityMeasuredDate', date);
                } catch (e) {
                    return [];
                }
            }

            $scope.getActivityLogPastData = function () {
                setStartDateAndEndDate();
                var getModel = {};
                getModel.FromDate = $scope._startDate;
                getModel.ToDate = $scope._endDate;
                getModel.UserId = $scope._playerDetail.UserId;
                getModel.PBActivityIds = $scope.currentActivityId.toString();
                getModel.SportsId = $scope._evtData.EventSportsId;
                $scope._playerActivityLogData = [];
                $scope._pastLogList = [];
                $scope._logDates = [];
                API.getWithParams('/report/PlayerActivityLogReport', getModel).then(function (data) {
                    var data = data.Data;
                    if (data && data.length) {
                        $scope._playerActivityLogData = data;
                        $scope._pastLogList = [];

                        angular.copy($scope._playerActivityLogData, $scope._pastLogList);

                        if ($scope._selectedActivityData && $scope._selectedActivityData.ActivitySets.length) {
                            var currentActivitySetId = $scope._selectedActivityData.ActivitySets[$scope._selectedActivityData.ActivitySets.length - 1].ActivitySetId;
                            var index = global.functiontofindIndexByKeyValue($scope._pastLogList, "PlayerActivitySetId", currentActivitySetId);

                            if (index != null) {
                                $scope._pastLogList.splice(index, 1);
                            }
                        }
                        var logDates = [];
                        //for (var i = 0; i < $scope._pastLogList.length; i++) {
                        //    $scope._pastLogList[i].ActivityMeasuredDate = moment.utc($scope._pastLogList[i].ActivityMeasuredDate).format("MM/DD/YYYY");
                        //    if (logDates.indexOf(moment.utc($scope._pastLogList[i].ActivityMeasuredDate).format("MM/DD/YYYY")) < 0) {
                        //        var formatedDate = moment.utc($scope._pastLogList[i].ActivityMeasuredDate).format("MM/DD/YYYY");
                        //        //var arrayDate = formatedDate.split('/');
                        //        //var currentDate=new Date();
                        //        logDates.push(formatedDate);
                        //    }
                        //    $scope._pastLogList[i].ActivityMeasuredDate = moment.utc($scope._pastLogList[i].ActivityMeasuredDate).format("MM/DD/YYYY");
                        //};
                        for (var i = 0; i < $scope._pastLogList.length; i++) {
                            $scope._pastLogList[i].EventStartDate = moment.utc($scope._pastLogList[i].EventStartDate).format("MM/DD/YYYY");
                            if (logDates.indexOf(moment.utc($scope._pastLogList[i].EventStartDate).format("MM/DD/YYYY")) < 0) {
                                var formatedDate = moment.utc($scope._pastLogList[i].EventStartDate).format("MM/DD/YYYY");
                                //var arrayDate = formatedDate.split('/');
                                //var currentDate=new Date();
                                logDates.push(formatedDate);
                            }
                            $scope._pastLogList[i].EventStartDate = moment.utc($scope._pastLogList[i].EventStartDate).format("MM/DD/YYYY");
                        };

                        var listOfFromattedLogDate = [];
                        for (var i = 0; i < logDates.length; i++) {
                            var arrayDate = logDates[i].split('/');
                            var dateStr = arrayDate[1] + "-" + arrayDate[0] + "-" + arrayDate[2]; //DD-MM-YYYY
                            listOfFromattedLogDate.push(dateStr);
                        };
                        listOfFromattedLogDate.sort(dmyOrdD);
                        var finalList = [];
                        for (var i = 0; i < listOfFromattedLogDate.length; i++) {
                            var arrayDate = listOfFromattedLogDate[i].split('-');
                            var strDate = arrayDate[1] + '/' + arrayDate[0] + '/' + arrayDate[2]; //MM/DD/YYYY
                            finalList.push(strDate);
                        };
                        $scope._logDates = [];
                        $scope._logDates = finalList;
                    }
                });
            };

            $scope.deleteActivityLog = function (activitySetId) {
                var deleteUrl = '/Scheduler/PlayerActivityMeasurementDeleteUseSetFalseCase/' + tryoutID + '/' + pbtActivityId;
                var useSet = $scope.currentActivity.UseSet;
                var pbtActivityId = $scope.executedActivity.PBTemplateActivityId;
                if (useSet) {
                    deleteUrl = '/Scheduler/PlayerActivityMeasurementDelete/' + tryoutID + '/' + pbtActivityId + '/' + activitySetId;
                }

                dialogService.showDialog("Delete Confirmation", "Do you want to delete this log?").then(function (res) {
                    API.delete(deleteUrl, { ShowLoader: true }).then(function (data) {
                        //refresh log
                        getActivityDataByTryoutId(tryoutID, $scope.currentActivityId, $scope.executedActivity.PBTemplateActivityId);
                        $scope.getActivityLogPastData();
                    });
                });
            };

            //Player activity note
            $scope._playerActivityNote = {};
            var initPlayerActivityNote = function () {
                $scope._playerActivityNote = {
                    ActivityName: $scope.executedActivity.ActivityName,
                    PbTemplateActivityId: $scope.executedActivity.PBTemplateActivityId,
                    TryoutId: tryoutID,
                    Note: "",
                    LastUpdatedDate: "",
                    LastUpdatedBy: ""
                };
            }

            var getplayerActivityNote = function (tryoutId, pbTemplateActivityId) {
                API.get("/ProgramBuilder/GetPlayerActivityNote/" + tryoutId + "/" + pbTemplateActivityId).then(function (data) {
                    initPlayerActivityNote();
                    if (data.Data) {
                        $scope._playerActivityNote.Note = data.Data.Note;
                        $scope._playerActivityNote.LastUpdatedDate = data.Data.LastUpdatedDate;
                        $scope._playerActivityNote.LastUpdatedBy = data.Data.LastUpdatedBy;
                    }
                });
            }

            $scope.openPlayerActivityNoteSlider = function () {
                getplayerActivityNote(tryoutID, $scope.executedActivity.PBTemplateActivityId);
                global.slideModalShow('#PlayerActivityNoteSlider', '.page-header', 'S');
            }

            $scope.savePlayerActivityNote = function () {
                if (!$scope._playerActivityNote.TryoutId || !$scope._playerActivityNote.PbTemplateActivityId) {
                    return;
                }
                var model = {
                    PbTemplateActivityId: $scope._playerActivityNote.PbTemplateActivityId,
                    TryoutId: $scope._playerActivityNote.TryoutId,
                    Note: $scope._playerActivityNote.Note
                };
                API.post("/ProgramBuilder/PlayerActivityNoteUpdate", JSON.stringify(model)).then(function (data) {
                    //close note slider
                    global.slideModalShow('#PlayerActivityNoteSlider', '.page-header', 'S');
                });
            }

            //Player activity note
            $scope._playerActivityNote = {};
            var initPlayerActivityNote = function () {
                $scope._playerActivityNote = {
                    ActivityName: $scope.executedActivity.ActivityName,
                    PbTemplateActivityId: $scope.executedActivity.PBTemplateActivityId,
                    TryoutId: tryoutID,
                    Note: "",
                    LastUpdatedDate: "",
                    LastUpdatedBy: ""
                };
            }

            var getplayerActivityNote = function (tryoutId, pbTemplateActivityId) {
                API.get("/ProgramBuilder/GetPlayerActivityNote/" + tryoutId + "/" + pbTemplateActivityId).then(function (data) {
                    initPlayerActivityNote();
                    if (data.Data) {
                        $scope._playerActivityNote.Note = data.Data.Note;
                        $scope._playerActivityNote.LastUpdatedDate = data.Data.LastUpdatedDate;
                        $scope._playerActivityNote.LastUpdatedBy = data.Data.LastUpdatedBy;
                    }
                });
            }

            $scope.openPlayerActivityNoteSlider = function () {
                getplayerActivityNote(tryoutID, $scope.executedActivity.PBTemplateActivityId);
                global.slideModalShow('#PlayerActivityNoteSlider', '.page-header', 'S');
            }

            $scope.savePlayerActivityNote = function () {
                if (!$scope._playerActivityNote.TryoutId || !$scope._playerActivityNote.PbTemplateActivityId) {
                    return;
                }
                var model = {
                    PbTemplateActivityId: $scope._playerActivityNote.PbTemplateActivityId,
                    TryoutId: $scope._playerActivityNote.TryoutId,
                    Note: $scope._playerActivityNote.Note
                };
                API.post("/ProgramBuilder/PlayerActivityNoteUpdate", JSON.stringify(model)).then(function (data) {
                    //close note slider
                    global.slideModalShow('#PlayerActivityNoteSlider', '.page-header', 'S');
                });
            }

            //Activity Description 

            $scope.openActivityDescription = function () {
                global.slideModalShow('#ActivityDescriptionSlider', '.page-header', 'S');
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

            var countDecimals = function (value) {
                if (Math.floor(value) === value) return 0;
                return value.toString().split(".")[1].length || 0;
            }


            $scope.isNumberKey = function (val, Type, dUnit) {
               
                var decLen = 0;
                var decUnit = 2;
                var prevVal = 0;

                if (val) {
                    decLen = countDecimals(val);
                } else {
                    decLen = 0;
                    return;
                }
             
                if (dUnit) {
                    decUnit = parseInt(dUnit.substr(dUnit.length - 1));
                } else {
                    decUnit = 2;
                }

                if (decLen > decUnit) {
                    var str = val.toString();
                    prevVal = parseFloat(str.slice(0, -1));
                }

                if (val) {
                    decLen = countDecimals(val);
                    if (decLen) {
                        if (decLen <= decUnit) {
                            prevVal = val;
                        } else {
                            $scope.currentActivity[Type] = prevVal;
                        }
                    }
                }
            };
           

            var getPbTemplateCoachSummary = function (tryoutId) {
                API.get("/ProgramBuilder/GetPbTemplateCoachSummary/" + tryoutId).then(function (data) {
                    initPbTemplateSummary();
                    if (data.Data) {
                        $scope.pbTemplateSummary.Strength = data.Data.Strength;
                        $scope.pbTemplateSummary.Weakness = data.Data.Weakness;
                        $scope.pbTemplateSummary.ActionPlan = data.Data.ActionPlan;
                    }
                });
            }
            
            global.sliderResize();

        }]);

})(angular.module('ProgramExecuteModule', []));