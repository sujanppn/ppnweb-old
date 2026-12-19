
(function (module) {

    module.controller('PlayerEvaluationCtrl', ['$scope', 'API', '$compile', '$location', 'blockUI', '$timeout', '$location', 'sharedEventDataService',
        'dialogService', '$rootScope',
        function ($scope, API, $compile, $location, blockUI, $timeout, $location, sharedEventDataService, dialogService, $rootScope) {

            var eventMetaID = '';

            var str = window.location.href;
            var n = str.indexOf("evaluation");

            $scope.isOtherModule = false;
            $scope.isTryOutModule = false;
            if (n < 0) {
                $scope.isOtherModule = true;
            }
            if (n > 0) {
                $scope.isTryOutModule = true;
            }

            var $currentEvent = null;

            var _orgId = 0;
            if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                _orgId = localStorage['_OrgId'];
            }

            var _sportsID = 0;
            $scope.tryoutID = '';
            $scope._sportsName = '';
            $scope.currentProgramTypeCode = "";
            $scope.currentPlayerJerseryNumber = "";

            if (localStorage._UserType == 'Coach') {
                if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                    _sportsID = localStorage._OrgSportsId;
                    $scope._sportsName = localStorage._OrgSportsName;
                }
            }

            $scope._eventFree = 0;
            $scope._isSingUpRequred = true;

            $scope._userFullName = '';
            if (localStorage['_FirstName'] && localStorage['_LastName']) {
                $scope._userFullName = localStorage['_FirstName'] + ' ' + localStorage['_LastName'];
            }
            $scope.tryoutTitle = '';
            $scope.TryoutDate;

            $scope.searchPlayers = '';
            $scope.tryoutPlayerList = [];
            var getTryoutPlayerList = function () {
                var filterOptions = {
                    Page: 1,
                    PageSize: 100,
                    Field: 'FullName',
                    Direction: 'asc',
                    EventMetaId: eventMetaID,
                    PositionIdList: '',
                    OwnerOrganizationId: _orgId,
                    SearchText: '',
                    AllInvitees: $scope._isSingUpRequred == false ? true : false,
                    ShowAll: true,
                    TryoutAttendOnly: false //($scope._evtData.ProgramTypeCode === 'TRYOUT') ? true : false
                };

                API.getWithParams('/scheduler/TryoutPlayerGet', filterOptions, { ShowLoader: true }).then(function (data) {

                    data = data.Data;
                    $scope.currentPlayerJerseryNumber = '';
                    if (data !== undefined && data !== null) {
                        $scope.tryoutPlayerList = data['TryoutPlayers'];
                        if (data['TryoutPlayers'].length > 0) {
                            if ($scope.tryoutID == '') {
                                $scope.tryoutID = $scope.tryoutPlayerList[0].TryOutId;

                                // $scope._tryoutDetail.TryOutNumber = $scope.tryoutPlayerList[0].TryOutNumber;

                                $scope.currentPlayerJerseryNumber = $scope.tryoutPlayerList[0].JerseyNumber;
                                getPlayerDetail(true);
                            }
                            else {
                                getPlayerDetail(true);
                            }
                            setTimeout(function () {
                                $('.pl-list').removeClass('active');
                                $('#try-' + $scope.tryoutID).addClass('active');
                            }, 0);
                        } else {
                            // $('#eval_content').html('').append('<div class="nTitle">No players</div>');
                            $scope.tryoutPlayerList = [];
                        }
                    }
                    else {
                        // $('#eval_content').html('').append('<div class="nTitle">No players</div>');
                        $scope.tryoutPlayerList = [];
                    }
                });
            };

            $scope._activityDetail = { TotalScore: 0, AverageScore: 0 };
            $scope.currentTab = '';
            var currentTabId = 0;

            $scope.evalGroupActivities = [];
            $scope.isCheckAttendanceTrue = false;

            var getEventDetail = function () {
                var detailParams = {
                    EventMetaId: eventMetaID,
                    OwnerOrganizationId: _orgId,
                    UserTimezone: global.userTimezoneOffset,
                    OverrideByEventTimeZone: true
                };
                API.getWithParams('/Scheduler/GetEventDetailById', detailParams).then(function (data) {
                    if (data && data.FeeAmount > 0) {
                        $scope._eventFree = 0;
                        $scope._eventFree = data.FeeAmount;
                    } else {
                        $scope._eventFree = 0;
                    }
                    $scope._evtData = data;
                    $scope._isSingUpRequred = data.IsSignUpRequired;
                    getTryoutPlayerList();
                });
            };

            $scope.$on('openEvaluationPage', function (event, data) {
                $scope.currentProgramTypeCode = "";
                eventMetaID = data.EventMetaId;
                var evtDetail = sharedEventDataService.getData();

                if (evtDetail && evtDetail.EventMetaId) {

                    $scope.currentProgramTypeCode = evtDetail.ProgramTypeCode;

                    eventMetaID = evtDetail.EventMetaId;
                    $scope._evtData = evtDetail;

                    $scope.tryoutTitle = data.Title;
                    $scope.TryoutDate = data.TryoutDate;
                    $scope.isCheckAttendanceTrue = data.IsCheckAttendanceFlag;

                    if ($scope._evtData && $scope._evtData.FeeAmount > 0) {
                        $scope._eventFree = 0;
                        $scope._eventFree = $scope._evtData.FeeAmount;
                    } else {
                        $scope._eventFree = 0;
                    }
                    $scope._isSingUpRequred = $scope._evtData.IsSignUpRequired;
                    getTryoutPlayerList();
                }
                else {
                    getEventDetail();
                }
                getColorCodes();
                $scope.openEvaluationSlider();
            });

            $scope.$on('closeEvaluationPage', function (event, data) {
                $scope.EvaluationPageSliderClose();
            });

            //Activity Sets cases
            var setDefaultActivitySets = function (activityList) {
                var len = activityList.length;
                for (var i = 0; i < len; i++) {
                    if (!activityList[i].ActivitySets.length) {
                        for (var j = 0; j < activityList[i].SetCount; j++) {
                            if (activityList[i].UseSet) {
                                activityList[i].ActivitySets.push({
                                    ActivitySetId: 0,
                                    MeasuredValue: 0.00,
                                    MeasuredValue2: 0.00,
                                    MeasuredValue3: 0.00,
                                    SetOrder: 1, //j + 1,
                                    Reps: activityList[i].RepCount, // initial value for sets & reps input
                                    //Sets: 1
                                });
                            }
                        }
                    }
                }
                return activityList;
            }

            var evaluationReady = false;
            var setActivityGroupwise = function () {
                
                $scope.evalGroupActivities = [];
                angular.forEach($scope._activityDetail.EvaluationGroups, function (obj) {

                    // evaluation point
                    if ($scope._activityDetail.Activities) {
                        for (var i = 0; i < $scope._activityDetail.Activities.length; i++) {
                            $scope._activityDetail.Activities[i].EvaluationPoint = $scope._activityDetail.Activities[i].EvaluationPoint == null ? -1 : $scope._activityDetail.Activities[i].EvaluationPoint;
                        }
                        setTimeout(function () {
                            evaluationReady = true;
                        }, 499);
                    }

                    var list = global.getMatchedListByProperty($scope._activityDetail.Activities, 'EvaluationGroup', obj.Value);

                    if (list !== null) {
                        //list = setDefaultActivitySets(list);
                        for (var i = 0; i < list.length; i++) {

                            if (list[i].ActivitySets && list[i].ActivitySets.length > 0) {
                                list[i].Sets = list[i].ActivitySets.length + 1;
                                list[i].Reps = 1;

                                var indexList = $scope.evalGroupActivities.indexOf(list);
                                if (indexList == -1) {
                                    $scope.evalGroupActivities.push(list);
                                }

                            } else {
                                list[i].Sets = 1;
                                list[i].Reps = 1;

                                var indexList = $scope.evalGroupActivities.indexOf(list);
                                if (indexList == -1) {
                                    $scope.evalGroupActivities.push(list);
                                }
                            }
                        }
                    }
                    else {
                        $scope.evalGroupActivities.push([]);
                    }
                });
            }

            $scope.allActivitiesIDs = [];

            var getActivityDetailByTab = function (actGroupId) {
                evaluationReady = false;
                API.get('/Scheduler/GetPlayerEvaluationInfo/' + $scope.tryoutID + '/' + actGroupId, { ShowLoader: true }).then(function (data) {

                    data = data.Data;

                    var activitiesList = data['Activities'];
                    $scope.PBTemplateActivityGroupId = data['PBTemplateActivityGroupId'];
                    $scope.IsActivityGroupComplete = data['IsActivityGroupComplete'];
                    $scope.allActivitiesIDs = [];
                    //for (var key in activitiesList) {
                    //    $scope.allActivitiesIDs.push(activitiesList[key].ActivityId);
                    //    //set Measurement value null if it is no input in it
                    //    if (!activitiesList[key].MeasuredValue || activitiesList[key].MeasuredValue === '0') {
                    //        activitiesList[key].MeasuredValue = "";
                    //    }
                    //    if (!activitiesList[key].MeasuredValue2 || activitiesList[key].MeasuredValue2 === '0') {
                    //        activitiesList[key].MeasuredValue2 = "";
                    //    }
                    //    if (!activitiesList[key].MeasuredValue3 || activitiesList[key].MeasuredValue3 === '0') {
                    //        activitiesList[key].MeasuredValue3 = "";
                    //    }
                    //}


                    if (!isNaN(data['TotalScore'])) {
                        data['TotalScore'] = Math.round(data['TotalScore'] * 100) / 100;
                    }

                    if (!isNaN(data['AverageScore'])) {
                        data['AverageScore'] = Math.round(data['AverageScore'] * 100) / 100;
                    }

                    $scope._activityDetail = data;
                    getEvaluationColor();

                    if ($scope._activityDetail.EvaluationGroups.length > 0) {
                        setActivityGroupwise();
                    }

                    $timeout(function () {
                        initEvaluationKnob();
                    }, 99);
                });
            };

            var getEvaluationColor = function () {
                var tempAvgScore = $scope._activityDetail.AverageScore;
                if (tempAvgScore.toString().indexOf('.') !== -1) {
                    tempAvgScore = parseInt(tempAvgScore.toString().substring(0, tempAvgScore.toString().indexOf('.')));
                }

                $scope._activityDetail['EvaluationColor'] = global.getMatchedPropertyByProperty($scope.scoreSetting['ScoreColorList'], 'EvaluationPoint', tempAvgScore, 'EvaluationColor');
            }



            var getPlayerDetail = function (isInit) {
                getColorCodes();
                var pathforTono = $location.search();
                if (pathforTono && pathforTono.tono > 0 && pathforTono.tono != null && pathforTono.tono != '') {
                    $scope.tryoutID = pathforTono.tono;
                }

                API.get('/Scheduler/GetTryoutProfessionalInfo/' + $scope.tryoutID + '/' + $scope._evtData.ProgramTemplateId + '/' + eventMetaID, { ShowLoader: true }).then(function (data) {

                    //var data = { "MsgCode": null, "IsError": false, "IsPartialError": false, "Message": [], "Data": { "TryOutId": 425236, "TryOutNumber": 29, "UserId": 11429, "FullName": "ADDKISON, Zachary", "BirthDate": "2002-06-24T00:00:00.000Z", "Age": 15, "UserProfileImage": "https://api.ppnsports.com/UserProfile/5d7468ae-9bc4-4c69-a0fe-0c71c8983fd2/profile.jpg", "HeightFeet": 6, "HeightInch": 3, "Weight": 215.00, "GraduationYear": null, "SportsDominants": [{ "Name": "Bats", "Value": "R" }, { "Name": "Throws", "Value": "R" }], "SeasonTeamName": null, "PositionName": "Starting Pitcher", "ActivityGroup": [{ "Id": "1", "Value": "Running" }, { "Id": "2", "Value": "Hitting" }, { "Id": "100", "Value": "Infield" }, { "Id": "101", "Value": "Outfield" }, { "Id": "4", "Value": "Pitching" }, { "Id": "5", "Value": "Catching" }, { "Id": "60", "Value": "Evaluation" }], "EventTitle": "College Scout Camp @ Oak Grove", "OrganizationName": "6 Tool University", "UseScore": true, "IsEvaluationComplete": false, "CompletedDate": null, "DueDate": "2018-10-27T21:00:00.000Z", "AssignedById": 3, "AssignedByName": "SPASSOFF, Darin (Coach)", "EvaluationCoaches": ["6 TOOL U", " Information", " DAY", " Brian", " ENTRY 2", " Data", " ENTRY 3", " Data", " ENTRY1", " Data", " SMITH", " Nick", " SPASSOFF", " Darin"], "OtherPositions": ["1B", " OF"], "IsProgramSkipped": false } };

                    data = data.Data;
                    if (data !== undefined && data !== null) {
                        //data.SportsDominants = JSON.parse(data.SportsDominants);
                        if (data.UserProfileImage === undefined || data.UserProfileImage === null || data.UserProfileImage === "") {
                            data.UserProfileImage = baseURL + '/Content/assets/images/ppn/user.jpg';
                        }

                        if (!data['GraduationYear']) {
                            data['GraduationYear'] = 'N/A';
                        }

                        if (!data['Weight']) {
                            data['Weight'] = 'N/A';
                        }
                        else {
                            data['Weight'] = data['Weight'] + ' lbs';
                        }

                        if (!data['HeightFeet']) {
                            data['HeightFeet'] = '0 ft.'
                        }

                        if (!data['HeightInch']) {
                            data['HeightInch'] = '0 inch.';
                        }

                        if (data['HeightFeet'] === '0 ft.' && data['HeightInch'] === '0 inch.') {
                            data['HeightString'] = 'N/A';
                        }
                        else {
                            data['HeightString'] = data['HeightFeet'] + ' ft. ' + data['HeightInch'] + ' inch.';
                        }

                        if (!data['PositionName']) {
                            data['PositionName'] = '';
                        }
                        else {
                            data['PositionName'] = '(' + data['PositionName'] + ')';
                        }

                        if (!data['SeasonTeamName']) {
                            data['SeasonTeamName'] = 'N/A';
                        }

                        $scope._tryoutDetail = data;

                        $scope._tryoutDetail.EvaluationCoaches = localStorage._Username;

                        //$timeout(function () {
                        //    $(".mytab").click(function (e) {
                        //        $('.current').removeClass('current');
                        //        $(this).addClass('current');
                        //        currentTabId = parseInt($(this).attr('actId'));
                        //        getActivityDetailByTab(currentTabId);
                        //        $scope.currentTab = $(this).attr('actName');
                        //        e.preventDefault();
                        //    });
                        //    if (isInit) {
                        //        $(".mytab[actid=" + $scope._tryoutDetail.ActivityGroup[0].Id + "]").trigger("click");
                        //    }
                        //}, 0);

                        if ($scope._tryoutDetail.ActivityGroup && $scope._tryoutDetail.ActivityGroup.length) {
                            if (isInit) {
                                $scope.switchActivityGroupTab($scope._tryoutDetail.ActivityGroup[0].Id);
                            }
                            else {
                                $scope.switchActivityGroupTab(currentTabId);
                            }
                        }

                    }
                });

                //get summary
                getPbTemplateCoachSummary($scope.tryoutID);
            };

            $scope.scoreSetting = {};

            $scope.switchActivityGroupTab = function (tabId) {

                $('.mytab').removeClass('current');
                $(".mytab[actid=" + tabId + "]").addClass('current');
                currentTabId = parseInt(tabId);
                $scope.currentTab = $(".mytab[actid=" + tabId + "]").attr('actName');
                getActivityDetailByTab(currentTabId);
                //   Evaluation point binding issue - quick fix
                $timeout(function () {
                    getActivityDetailByTab(currentTabId);
                }, 300);
            };

            var getMeasurementValueOptions = function () {

                var colorValueTemplate = kendo.template($("#colorValueTemplate").html());
                var colorOptionTemplate = kendo.template($("#colorOptionTemplate").html());
                try {
                    if (!$scope.scoreSetting.EvaluationScore.UseColorCode) {
                        colorValueTemplate = kendo.template($("#colorOptionTemplate2").html());
                        colorOptionTemplate = kendo.template($("#colorValueTemplate2").html());
                    }
                } catch (e) { }

                $scope.measurementValueOptions = {
                    dataSource: $scope.scoreSetting['ScoreColorList'],
                    dataTextField: "EvaluationColor",
                    dataValueField: "EvaluationPoint",
                    valueTemplate: colorValueTemplate,
                    template: colorOptionTemplate
                };
            };

            var getColorCodes = function () {
                API.get('/OrgSettings/GetOrgEvaluationScoreSettings/' + localStorage._OrgId).then(function (data) {
                    var colorList = [];
                    colorList = [{ EvaluationColor: '#000', EvaluationPoint: -1, DisplayText: 'N/A' }];
                    angular.forEach(data['ScoreColorList'], function (obj, key) {
                        colorList.push({ EvaluationColor: obj.EvaluationColor, EvaluationPoint: obj.EvaluationPoint, DisplayText: obj.EvaluationPoint });
                    });

                    data['ScoreColorList'] = colorList;
                    $scope.scoreSetting = data;
                    getMeasurementValueOptions();
                });
            };

            //getColorCodes();

            var calculateAccuracyPercentage = function () {
                $scope.currentAccuracy.Strikes = parseInt($scope.currentAccuracy.Strikes);
                $scope.currentAccuracy.Balls = parseInt($scope.currentAccuracy.Balls);
                var total = $scope.currentAccuracy.Strikes + $scope.currentAccuracy.Balls;
                if (total > 0) {
                    $scope.currentAccuracy.Percentage = Math.round((($scope.currentAccuracy.Strikes) * 100 / total) * 100) / 100;
                }
                else {
                    $scope.currentAccuracy.Percentage = 0;
                }
            }

            var initializeAccuracyModel = function () {
                $scope.currentAccuracy = {
                    Strikes: 0,
                    Balls: 0,
                    Percentage: 0,
                    index: 0,
                    parentIndex: 0,
                    isGroup: false,
                    ActivityName: ''
                };
            };

            initializeAccuracyModel();

            $scope.openAccuracyModal = function (activity, isGroup, index, parentIndex) {
                initializeAccuracyModel();
                $scope.currentAccuracy.Strikes = activity.Strikes;
                $scope.currentAccuracy.Balls = activity.Balls;
                $scope.currentAccuracy.ActivityName = activity.ActivityName;
                $scope.currentAccuracy.index = index;
                $scope.currentAccuracy.parentIndex = parentIndex;
                $scope.currentAccuracy.isGroup = isGroup;

                calculateAccuracyPercentage();

                $('#accuracyModal').modal('show');
            }

            $scope.onAccuracyChange = function () {
                calculateAccuracyPercentage();
            }

            $scope.setAccuracy = function () {
                if ($scope.currentAccuracy.isGroup) {
                    $scope.evalGroupActivities[$scope.currentAccuracy.parentIndex][$scope.currentAccuracy.index]['AccuracyValue'] = $scope.currentAccuracy.Percentage;
                    $scope.evalGroupActivities[$scope.currentAccuracy.parentIndex][$scope.currentAccuracy.index]['Strikes'] = $scope.currentAccuracy.Strikes;
                    $scope.evalGroupActivities[$scope.currentAccuracy.parentIndex][$scope.currentAccuracy.index]['Balls'] = $scope.currentAccuracy.Balls;

                }
                else {
                    $scope._activityDetail.Activities[$scope.currentAccuracy.index] = $scope.currentAccuracy.Percentage;
                }

                $('#accuracyModal').modal('hide');
            }

            $scope.calculateEvaluation = function () {
                var total = 0;
                var totalLength = $scope._activityDetail.Activities.length;
                angular.forEach($scope._activityDetail.Activities, function (obj, key) {

                    if (!obj.EvaluationPoint || obj.EvaluationPoint === '0' || obj.EvaluationPoint < 0) {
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

                    if (!obj.EvaluationPoint || obj.EvaluationPoint === '0' || obj.EvaluationPoint < 0) {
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
                        if (!isNaN(subTotal)) {
                            total += subTotal;
                        }
                    }
                }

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
            }

            $scope.saveAllData = function () {

                var model = {
                    TryoutId: $scope.tryoutID,
                    ActivityNote: $scope._activityDetail.Note,
                    ActivityGroup: []
                };

                angular.forEach($scope._activityDetail.Activities, function (obj, key) {
                    model.ActivityGroup.push({
                        ProgramTemplateActivityId: obj.ActivityId,
                        MeasuredValue: obj.MeasuredValue || 0,
                        MeasuredValue2: obj.MeasuredValue2 || 0,
                        MeasuredValue3: obj.MeasuredValue3 || 0,
                        HasAccuracy: obj.HasAccuracy || 0,
                        AccuracyValue: obj.HasAccuracy || 0,
                        Strikes: obj.HasAccuracy ? obj.Strikes : 0,
                        Balls: obj.HasAccuracy ? obj.Balls : 0,
                        EvaluationPoint: obj.EvaluationPoint < 0 ? null : obj.EvaluationPoint,
                        ActivitySets: obj.ActivitySets
                    });
                });

                API.post('/Scheduler/PlayerActivityMeasurementUpdate', JSON.stringify(model)).then(function (data) {
                    getActivityDetailByTab(currentTabId);
                });

            }

            //save measurements activitywise
            $scope.logActivityData = function (activity) {
                //return;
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
                model.TryoutId = $scope.tryoutID;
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
                var config = {
                    ShowLoader: true,
                    HideSuccessMsgForMsgCodes: ["DUP"]
                    //ShowSuccessMessage: true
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
                            //	activity.MeasuredValue = '';
                            //	activity.MeasuredValue2 = '';
                            //	activity.MeasuredValue3 = '';
                            //}
                        });
                    }
                    else {
                        $scope.switchActivityGroupTab(currentTabId);
                        //if (activity.UseSet) {
                        //	activity.MeasuredValue = '';
                        //	activity.MeasuredValue2 = '';
                        //	activity.MeasuredValue3 = '';
                        //	activity.Reps = 1;
                        //	activity.Sets = 1;
                        //}
                    }
                });
            };

            //save evaluation point
            $scope.saveEvaluationPoint = function (point, pbTemplateActivityId) {


                if (point === undefined || point === '' || point === "null" || !evaluationReady) {
                    return;
                }
                if (point < 0 || point === '-1') {
                    point = null;
                }

                var model = {
                    TryoutId: $scope.tryoutID,
                    PBTemplateActivityId: pbTemplateActivityId,
                    EvaluationPoint: point
                };

                API.post('/ProgramBuilder/PlayerActivityMeasurementEvaluation', JSON.stringify(model)).then(function (data) {
                    //refresh evaluation point
                    $scope.switchActivityGroupTab(currentTabId);
                });
            };

            $scope.deleteActivityLog = function (activitySetId, activity) {
                var pbtActivityId = activity.ActivityId;
                var deleteUrl = '/Scheduler/PlayerActivityMeasurementDeleteUseSetFalseCase/' + $scope.tryoutID + '/' + pbtActivityId;

                if (activity.UseSet) {
                    deleteUrl = '/Scheduler/PlayerActivityMeasurementDelete/' + $scope.tryoutID + '/' + pbtActivityId + '/' + activitySetId;
                }

                dialogService.showDialog("Delete Confirmation", "Do you want to delete this log?").then(function (res) {
                    API.delete(deleteUrl, { ShowLoader: true }).then(function (data) {
                        //refresh log
                        $scope.switchActivityGroupTab(currentTabId);
                    });
                });
            };

            $scope.goBack = function () {
                var redirect = '/registrant?id=' + eventMetaID + '&name=' + $scope._tryoutDetail.EventTitle;
                $location.url(redirect);

            }

            $scope.setOffer = function () {
                $scope.$parent.openAttendenceContractOfferSlider($scope.tryoutID, $scope.isCheckAttendanceTrue, getTryoutPlayerList);
            };

            //complete
            $scope._markAsComplete = function (isComplete) {
                if (!$scope.tryoutID || $scope.tryoutID === '0') {
                    return;
                }

                API.post('/Scheduler/SetEvaluationComplete/' + $scope.tryoutID + '/' + isComplete, { ShowLoader: true }).then(function (res) {
                    getPlayerDetail(false);
                });
            };

            //Show activity detail
            $scope._previewActivity = function (ptActivityId, activityId) {
                if (ptActivityId) {
                    //$scope.$broadcast('ActivityPreview', ptActivityId, activityId);
                    $rootScope.rs_ActivityPreview(ptActivityId, activityId);
                }
                else {
                    alert("Premission denied.");
                }
            };

            $scope.loadPlayerData = function (jerseyNumber, tryoutId, e) {

                $currentEvent = e;
                $scope.currentPlayerJerseryNumber = '';
                $scope.currentPlayerJerseryNumber = jerseyNumber;
                $scope.tryoutID = tryoutId;

                try {

                    if (e && e.target) {
                        $('.pl-list').removeClass('active');
                        $(e.target).closest('.pl-list').addClass('active');
                    }
                }
                catch (e) {

                }
                setTimeout(function () {
                    getPlayerDetail(false);
                }, 500);

            };

            //$scope.isNumberKey = function (val, Type, dUnit) {

            //    var decLen = 0;
            //    var decUnit = 0;
            //    var prevVal = 0;

            //    prevVal = currentActivityPrev[Type];
            //    if (dUnit) {
            //        decUnit = parseInt(dUnit.substr(dUnit.length - 1));
            //    } else {
            //        decUnit = 2;
            //    }
            //    if (val) {
            //        decLen = countDecimals(val);
            //        if (decLen) {
            //            if (decLen <= decUnit) {
            //                prevVal = val;
            //                currentActivityPrev[Type] = val;
            //            } else {
            //                $scope.currentActivity[Type] = prevVal;
            //                prevVal = 0;
            //            }
            //        }
            //    }
            //};
            var countDecimals = function (value) {
                if (Math.floor(value) === value) return 0;
                return value.toString().split(".")[1].length || 0;
            }
            var decLen = 0;
            var decUnit = 2;
            var prevVal = 0;
            $scope.getCurrentActivityOnKeyUp = function (cA, mValue, dUnit) {
                var val = cA[mValue];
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
                    console.log(decLen);
                    if (decLen <= decUnit) {
                        prevVal = val;
                    } else {
                        cA[mValue] = prevVal;
                    }
                }
            }


            $scope._activityWiseUndoComplete = function (item) {
                var pbTemplateActivityId = item.ActivityId;
                var tryoutId = $scope.tryoutID;
                API.post('/Scheduler/PlayerActivitySetAsComplete/' + tryoutId + '/' + pbTemplateActivityId + '/' + false + '/' + $scope._tryoutDetail.UserId).then(function (data) {
                    $scope.loadPlayerData($scope.currentPlayerJerseryNumber, $scope.tryoutID, $currentEvent);
                });
            };

            $scope._allActivityWiseComplete = function () {
                var tryoutId = $scope.tryoutID;
                API.post('/Scheduler/PlayerActivityGroupSetAsComplete/' + tryoutId + '/' + $scope.PBTemplateActivityGroupId + '/' + true + '/' + $scope._tryoutDetail.UserId).then(function (data) {
                    $scope.loadPlayerData($scope.currentPlayerJerseryNumber, $scope.tryoutID, $currentEvent);
                });
            };
            $scope._allActivityWiseUndoComplete = function () {
                var tryoutId = $scope.tryoutID;
                API.post('/Scheduler/PlayerActivityGroupSetAsComplete/' + tryoutId + '/' + $scope.PBTemplateActivityGroupId + '/' + false + '/' + $scope._tryoutDetail.UserId).then(function (data) {
                    $scope.loadPlayerData($scope.currentPlayerJerseryNumber, $scope.tryoutID, $currentEvent);
                });
            };

            $scope._activityWiseComplete = function (item) {
                var pbTemplateActivityId = item.ActivityId;
                var tryoutId = $scope.tryoutID;
                API.post('/Scheduler/PlayerActivitySetAsComplete/' + tryoutId + '/' + pbTemplateActivityId + '/' + true + '/' + $scope._tryoutDetail.UserId).then(function (data) {
                    $scope.loadPlayerData($scope.currentPlayerJerseryNumber, $scope.tryoutID, $currentEvent);
                });
            };

            $scope._skipActivityCurrent = function (item) {
                var pbTemplateActivityId = item.ActivityId;
                var tryoutId = $scope.tryoutID;
                API.post('/Scheduler/SetActivitySkip/' + tryoutId + '/' + pbTemplateActivityId + '/' + true ).then(function (data) {
                    $scope.loadPlayerData($scope.currentPlayerJerseryNumber, $scope.tryoutID, $currentEvent);
                });
            };

            $scope._undoSkipActivityCurrent = function (item) {
                var pbTemplateActivityId = item.ActivityId;
                var tryoutId = $scope.tryoutID;
                API.post('/Scheduler/SetActivitySkip/' + tryoutId + '/' + pbTemplateActivityId + '/' + false).then(function (data) {
                    $scope.loadPlayerData($scope.currentPlayerJerseryNumber, $scope.tryoutID, $currentEvent);
                });
            };

            //$scope.loadPlayerData = function (tryoutId, e) {

            //    if ($scope.isTryOutModule) {
            //        $scope.tryoutID = tryoutId;
            //        $('.pl-list').removeClass('active');
            //        $(e.target).closest('.pl-list').addClass('active');

            //        var urlC = window.location.href;
            //        if (urlC.indexOf('tnPly') > 0) {
            //            var newStr = urlC.substring(0, urlC.indexOf('tnPly') + 'tnPly'.length);
            //            window.location.href = newStr + "=ton&tono=" + tryoutId;
            //        } else {
            //            window.location.href = urlC + "&tnPly=ton&tono=" + tryoutId;
            //        }

            //        setTimeout(function () {
            //            getPlayerDetail(false);
            //        }, 500);
            //    }

            //    if ($scope.isOtherModule) {

            //        $scope.tryoutID = tryoutId;
            //        $('.pl-list').removeClass('active');
            //        $(e.target).closest('.pl-list').addClass('active');

            //        setTimeout(function () {
            //            getPlayerDetail(false);
            //        }, 200);
            //    }


            //};

            $scope.selectInputText = function (e) {
                setTimeout(function () {
                    $(e.target).select();
                }, 0);
            }

            $scope.knobOptions = {
                readOnly: true,
                width: 200,
                height: 200,
                thickness: .5,
                format: function (value) {
                    return value + '%';
                }
            }

            var initEvaluationKnob = function () {
                $scope.knobOptionsEvalScore = {
                    readOnly: true,
                    width: 100,
                    height: 100,
                    thickness: .2,
                    fgColor: $scope._activityDetail['EvaluationColor'] || '#000',
                    displayInput: false
                }

                var knobHtml = '<label class="num-label" style="color: ' + $scope._activityDetail['EvaluationColor'] + ' !important">{{_activityDetail.AverageScore}}</label>' +
                    '<knob knob-data="_activityDetail.TotalScore" knob-options="knobOptionsEvalScore" class="dial"></knob>' +
                    '<div class="text-center evaltotallabel-wrapper"><label class="top5  evaltotallabel">Total</label></div>';

                var element = $('.customKnob').html('').append(knobHtml);

                $compile(element.contents())($scope);
            }

            $scope.openEvaluationSlider = function () {
                global.slideModalShow('#EvaluationPageSlider', '.page-header', 'F');
            }

            $scope.EvaluationPageSliderCloseBtn = function () {
                // $location.url('/evaluation/');
                //$scope._tryoutDetail = {};
                //$scope.tryoutID = '';
                //var registrant = 'regp'
                //var redirect = '/evaluation/' + '?orp=' + registrant + '&eid=' + eventMetaID + '&et=' + $scope.tryoutTitle + '&td=' + $scope.TryoutDate;
                //$location.url(redirect);

                $scope.EvaluationPageSliderClose();
            };

            $scope.EvaluationPageSliderClose = function () {
                $scope._tryoutDetail = {};
                $scope.tryoutID = '';
                global.slideModalShow('#EvaluationPageSlider', '.page-header', 'F');
                $('#EvaluationPageSlider.popupSlide').removeAttr('size');
            };

            $scope.EvaluationPageSliderCloseBtnFromOther = function () {

                $scope.EvaluationPageSliderClose();
            };

            $scope.EvaluationPageSliderCompExp = function () {
                global.slideModalMinMax('#EvaluationPageSlider', '.page-header', 'F');
            };

            $scope.isAdminHideShow = false;
            $scope.isAdminHideShow = global.isOrgAdmin();

            //Add player section
            $scope._getPlayerListSlider = function () {
                var data = {};
                data.EventFee = $scope._eventFree;
                data.EventMetaId = eventMetaID;
                data.IsSingUpRequred = $scope._isSingUpRequred;
                $scope.$parent.executeEvaluationFromOnlyTryout(data, getTryoutPlayerList);

                // $scope.$broadcast('openPlayersListSlider', data, getTryoutPlayerList);

            };

            //Note
            $scope.saveActivityNote = function (note) {
                if (!$scope.tryoutID || $scope.tryoutID === '0') {
                    return;
                }

                var model = {
                    TryoutId: $scope.tryoutID,
                    Note: note
                };
                API.post('/ProgramBuilder/PlayerActivityGroupNoteUpdate', JSON.stringify(model)).then(function (res) {

                });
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

            var getPbTemplateCoachSummary = function (tryoutId) {
                API.get("/ProgramBuilder/GetPbTemplateCoachSummary/" + tryoutId).then(function (data) {
                    initPbTemplateSummary();
                    if (data.Data) {
                        $scope.pbTemplateSummary.Strength = data.Data.Strength;
                        $scope.pbTemplateSummary.Weakness = data.Data.Weakness;
                        $scope.pbTemplateSummary.ActionPlan = data.Data.ActionPlan;
                        $scope.pbTemplateSummary.CoachNotes = data.Data.CoachNotes;
                    }
                });
            }

            $scope.savePbTemplateCoachSummary = function () {
                var model = {
                    TryoutId: $scope.tryoutID,
                    Strength: $scope.pbTemplateSummary.Strength,
                    Weakness: $scope.pbTemplateSummary.Weakness,
                    ActionPlan: $scope.pbTemplateSummary.ActionPlan,
                    CoachNotes: $scope.pbTemplateSummary.CoachNotes
                };
                API.post("/ProgramBuilder/PbTemplateCoachSummaryUpdate", model).then(function (data) {

                });
            }

        }]);
})(angular.module('AdminCoachModuleSPA'));