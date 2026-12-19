(function (module) {

    module.controller('MvProgramExecuteCtrl', ['$scope', '$http', '$routeParams', '$location', '$compile', 'API', '$rootScope', '$timeout', 'groupEventDataService',
        '$filter', 'sharedEventDataService',
        function ($scope, $http, $routeParams, $location, $compile, API, $rootScope, $timeout, groupEventDataService, $filter, sharedEventDataService) {

            $scope.userType = window.GlbUserType ? window.GlbUserType.toLowerCase() : "";
            $scope.isCoachAdmin = false;
            $scope.isCoachExecutive = false;
            $scope.isCoach = false;
            $scope.isPlayer = false;

            $scope._isUpdateBtn = false;
            $scope._isSaveBtn = false;

            $scope._currentDate = new Date();
            if ($scope.userType == 'coach' || $scope.userType == 'Coach') {
                $scope.isCoach = true;
                if (GlbCoachRole && GlbCoachRole == 'Org_Admin') {
                    $scope.isCoachAdmin = true;
                }
                if (GlbCoachRole && GlbCoachRole == 'Org_Executive') {
                    $scope.isCoachExecutive = true;
                }
            }
            if ($scope.userType == 'player' || $scope.userType == 'Player') {
                $scope.isPlayer = true;
            }
            var _orgId = 0;
            var eventMetaId = 0;
            var tryoutId = 0;
            eventMetaId = $routeParams.eventMetaId;

            $scope._setHeaderProgramType = '';
            $scope._setHeaderActivityType = '';

            $scope._evtData = sharedEventDataService.getData();

            $scope._allActivitySets = [];
            $scope._logDates = [];
            $scope._pastLogList = [];
            var getEventDetailById = function () {

                $scope.detailParams = {
                    EventMetaId: $routeParams.eventMetaId,
                    OwnerOrganizationId: _orgId,
                    UserTimezone: GlbUserTimeZoneOffSet,
                };

                API.getWithParams('/Scheduler/GetEventDetailByIdMobileView', $scope.detailParams, { ShowLoader: true }).then(function (data) {

                    if (data != undefined) {
                        $scope._evtData = {};
                        $scope._evtData = data;
                        //share event data across different slider
                        sharedEventDataService.resetData();
                        sharedEventDataService.setData(data);
                        $scope._setHeaderProgramType = $scope._evtData.ProgramTypeCode;
                    }

                }, function (res) {
                    $scope.isEventFound = false;
                });
            };

            if (global.isEmpty($scope._evtData)) {
                getEventDetailById();
            } else {
                $scope._setHeaderProgramType = $scope._evtData.ProgramTypeCode;
            }

            $scope._currentActivityImg = "";
            $scope._selectedActivityId = 0;
            $scope._selectedActivity = {};
            $scope._tryoutDetail = {};
            $scope._activityDetail = { TotalScore: 0, AverageScore: 0 };
            $scope.scoreSetting = {};
            $scope.currentActivityGroupId = 0;
            $scope.currentActivityGroupIndex = 0;
            $scope._pastLogList = [];
            var _userId = 0;
            if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                _orgId = localStorage['_OrgId'];
            }
            var mobileExecuteAccordionInit = function () {
                $('#foo2').carouFredSel({
                    auto: false,
                    responsive: true,
                    width: '100%',
                    scroll: 1,
                    items: {
                        width: 400,
                        //	height: '30%',	//	optionally resize item-height
                        visible: {
                            min: 1,
                            max: 1
                        }
                    },
                    prev: '#prev2',
                    next: '#next2',
                    pagination: "#pager2",
                    mousewheel: false,
                    swipe: {
                        onMouse: false,
                        onTouch: false
                    }
                });
            };
            $scope._isUpdateBtn = false;
            $scope._isSaveBtn = true;

            $scope._minimumV = '';
            $scope._minimumV2 = '';
            $scope._minimumV3 = '';
            $scope.yesNo = {};
            $scope.yesNo.isYesNoMeasuredValue = false;
            $scope.yesNo.isYesNoMeasuredValue2 = false;
            $scope.yesNo.isYesNoMeasuredValue3 = false;

            $scope._isShowSetCounter = false;
            $scope.setModel = {};
            $scope.setModel.CurrentSetVal = 1;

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
                                    SetOrder: j + 1,
                                    Reps: activityList[i].RepCount
                                });
                            }
                        }
                    }
                }
                return activityList;
            };
            var setActivityGroupwise = function () {
                $scope.evalGroupActivities = [];
                angular.forEach($scope._activityDetail.EvaluationGroups, function (obj) {
                    var list = global.getMatchedListByProperty($scope._activityDetail.Activities, 'EvaluationGroup', obj.Value);
                    if (list !== null) {
                        $scope.evalGroupActivities.push(list);
                    }
                    else {
                        $scope.evalGroupActivities.push([]);
                    }
                });
                if ($scope._selectedActivityId > 0) {
                    var item = {};
                    for (var i = 0; i < $scope._activityDetail.Activities.length; i++) {
                        if ($scope._activityDetail.Activities[i].ActivityId == $scope._selectedActivityId) {
                            item = $scope._activityDetail.Activities[i];
                            $scope._selectedActivityData = {};

                            //set order max value
                            var maxSetOrder = getMaxSetOrder(item.ActivitySets);
                            if (!maxSetOrder) {
                                $scope.setModel.CurrentSetVal = 1;
                            }
                            else {
                                $scope.setModel.CurrentSetVal = maxSetOrder + 1;
                            }
                            item.Reps = 1;

                            //if ($scope.currentActivity.Sets && !$scope.executedActivity.AllowMultiRepsMeasurement) {
                            //    //data.Sets = $scope.currentActivity.Sets + 1;
                            //    data.Reps = $scope.currentActivity.Reps;
                            //}

                            if (!$scope._isShowSetCounter) {
                                $scope.setModel.CurrentSetVal = 1;
                            }

                            angular.copy(item, $scope._selectedActivity);
                            angular.copy(item, $scope._selectedActivityData);

                            if ($scope._selectedActivityData.UseSet) {
                                $scope._selectedActivity.MeasuredValue = '';
                                $scope._selectedActivity.MeasuredValue2 = '';
                                $scope._selectedActivity.MeasuredValue3 = '';
                            } else {
                                $scope._selectedActivity.MeasuredValue = ($scope._selectedActivity.MeasuredValue && $scope._selectedActivity.MeasuredValue != '0') ? $scope._selectedActivity.MeasuredValue : '';
                                $scope._selectedActivity.MeasuredValue2 = ($scope._selectedActivity.MeasuredValue2 && $scope._selectedActivity.MeasuredValue2 != '0') ? $scope._selectedActivity.MeasuredValue2 : '';
                                $scope._selectedActivity.MeasuredValue3 = ($scope._selectedActivity.MeasuredValue3 && $scope._selectedActivity.MeasuredValue3 != '0') ? $scope._selectedActivity.MeasuredValue3 : '';

                                if ($scope._selectedActivity.MeasuredValue || $scope._selectedActivity.MeasuredValue2 || $scope._selectedActivity.MeasuredValue3) {
                                    $scope._isUpdateBtn = true;
                                    $scope._isSaveBtn = false;
                                } else {
                                    $scope._isUpdateBtn = false;
                                    $scope._isSaveBtn = true;
                                }
                            }
                            $scope.pastLog();
                            break;
                        }
                    }
                }
            };
            var getEvaluationColor = function () {
                var tempAvgScore = $scope._activityDetail.AverageScore;
                if (tempAvgScore.toString().indexOf('.') !== -1) {
                    tempAvgScore = parseInt(tempAvgScore.toString().substring(0, tempAvgScore.toString().indexOf('.')));
                }
                $scope._activityDetail['EvaluationColor'] = global.getMatchedPropertyByProperty($scope.scoreSetting['ScoreColorList'], 'EvaluationPoint', tempAvgScore, 'EvaluationColor');
            }


            var getActivityDetailByTab = function (actGroupId) {
                API.get('/Scheduler/GetPlayerEvaluationInfo/' + tryoutId + '/' + actGroupId, { ShowLoader: true }).then(function (data) {
                    $scope._activityDetail = {};
                    if (data.Data) {
                        $scope._activityDetail = data.Data;
                        if (!isNaN($scope._activityDetail['TotalScore'])) {
                            $scope._activityDetail['TotalScore'] = Math.round($scope._activityDetail['TotalScore'] * 100) / 100;
                        }
                        if (!isNaN($scope._activityDetail['AverageScore'])) {
                            $scope._activityDetail['AverageScore'] = Math.round($scope._activityDetail['AverageScore'] * 100) / 100;
                        }
                        if ($scope._activityDetail.EvaluationGroups.length > 0) {
                            setActivityGroupwise();
                        }
                        setTimeout(function () {
                            mobileExecuteAccordionInit();
                        }, 1000);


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
            $scope.itemOfEvalGroupActivities = function (item) {
                $scope._isUpdateBtn = false;
                $scope._isSaveBtn = false;

                $scope._setHeaderActivityType = item.ActivityTypeName;
                $scope._selectedActivityId = item.ActivityId;
                $scope._selectedActivity = {};

                //set order max value   first time load
                var maxSetOrder = getMaxSetOrder(item.ActivitySets);
                if (!maxSetOrder) {
                    $scope.setModel.CurrentSetVal = 1;
                }
                else {
                    $scope.setModel.CurrentSetVal = maxSetOrder + 1;
                }
                item.Reps = 1;

                //if ($scope.currentActivity.Sets && !$scope.executedActivity.AllowMultiRepsMeasurement) {
                //    //data.Sets = $scope.currentActivity.Sets + 1;
                //    data.Reps = $scope.currentActivity.Reps;
                //}

                //if ($scope._isShowSetCounter) {
                //    $scope.setModel.CurrentSetVal = 1;
                //}


                angular.copy(item, $scope._selectedActivity);
                $scope._selectedActivityData = {};
                angular.copy(item, $scope._selectedActivityData);

                if ($scope._selectedActivityData.UseSet) {
                    $scope._selectedActivity.MeasuredValue = '';
                    $scope._selectedActivity.MeasuredValue2 = '';
                    $scope._selectedActivity.MeasuredValue3 = '';
                } else {
                    $scope._selectedActivity.MeasuredValue = ($scope._selectedActivity.MeasuredValue && $scope._selectedActivity.MeasuredValue != '0') ? $scope._selectedActivity.MeasuredValue : '';
                    $scope._selectedActivity.MeasuredValue2 = ($scope._selectedActivity.MeasuredValue2 && $scope._selectedActivity.MeasuredValue2 != '0') ? $scope._selectedActivity.MeasuredValue2 : '';
                    $scope._selectedActivity.MeasuredValue3 = ($scope._selectedActivity.MeasuredValue3 && $scope._selectedActivity.MeasuredValue3 != '0') ? $scope._selectedActivity.MeasuredValue3 : '';

                    if ($scope._selectedActivity.MeasuredValue || $scope._selectedActivity.MeasuredValue2 || $scope._selectedActivity.MeasuredValue3) {
                        $scope._isUpdateBtn = true;
                        $scope._isSaveBtn = false;
                    } else {
                        $scope._isUpdateBtn = false;
                        $scope._isSaveBtn = true;
                    }
                }

                if ($scope._selectedActivity.AllowNegativeMeasurement1) {
                    $scope._minimumV = '';
                } else {
                    $scope._minimumV = 0;
                }

                if ($scope._selectedActivity.AllowNegativeMeasurement2) {
                    $scope._minimumV2 = '';
                } else {
                    $scope._minimumV2 = 0;
                }

                if ($scope._selectedActivity.AllowNegativeMeasurement3) {
                    $scope._minimumV3 = '';
                } else {
                    $scope._minimumV3 = 0;
                }

                if ($scope._selectedActivity.AllowMultiRepsMeasurement) {
                    $scope._isShowSetCounter = true;
                } else {
                    $scope._isShowSetCounter = false;
                }

                //tryoutId
                getPbTemplateCoachSummary(tryoutId);

                groupCurrentLog();

                $timeout(function () {
                    $('.triggerPanel').parents('.ppn-mv-tab-panel-wrapper').find('.triggerPanel').removeClass('active');
                    $('#activityId').addClass('active');
                    var targetPanel = $('.triggerPanel').attr('targetPanel');
                    $('.triggerPanel').parents('.ppn-mv-tab-panel-wrapper').find('.ppn-mv-panel').css({ 'display': 'none' });
                    $('#activityId').parents('.ppn-mv-tab-panel-wrapper').find(targetPanel).css({ 'display': 'block' });
                }, 100);
                initSlider.callSlider('#activityDetail');
                $('#programWiseSetId .fixed-footer').hide();

                $('#activityDetail .fixed-footer').show();
            };

            $scope.goToActivitypage = function () {
                $('#programWiseSetId .fixed-footer').show();

                $('#activityDetail .fixed-footer').hide();
            };

            var getTryoutPlayerList = function () {
                var filterOptions = {
                    Page: 1,
                    PageSize: 100,
                    Field: 'FullName',
                    Direction: 'asc',
                    EventMetaId: eventMetaId,
                    PositionIdList: '',
                    OwnerOrganizationId: _orgId,
                    SearchText: '',
                    AllInvitees: false,
                    ShowAll: true
                };
                API.getWithParams('/scheduler/TryoutPlayerGet', filterOptions, { ShowLoader: true }).then(function (data) {
                    if (data && data.Data) {
                        data = data.Data;
                        $scope.tryoutPlayerList = data['TryoutPlayers'];
                        if ($scope.tryoutPlayerList.length > 0) {
                            _userId = $scope.tryoutPlayerList[0].UserId;
                            getPlayerDetail(true);
                        }
                    }
                });
            };
            $scope.switchActivityGroupTab = function (tabId) {
                var currentTabId = parseInt(tabId);
                getActivityDetailByTab(currentTabId);
            };
            var getPlayerDetail = function (isInit) {
                var executeUrl = '/Scheduler/GetPlayerExecuteInfoMV/' + eventMetaId;
                API.get(executeUrl, { ShowLoader: true }).then(function (data) {
                    if (data['Data'] && data['Data'].TryOutId) {
                        tryoutId = data['Data'].TryOutId;
                        _userId = data['Data'].UserId;
                        $scope._tryoutDetail = data['Data'];
                        if ($scope._tryoutDetail.ActivityGroup && $scope._tryoutDetail.ActivityGroup.length) {
                            $scope.switchActivityGroupTab($scope._tryoutDetail.ActivityGroup[0].Id);
                            $scope.currentActivityGroupId = $scope._tryoutDetail.ActivityGroup[0].Id;
                            $scope.currentActivityGroupIndex = 0;
                        }
                    }
                });
            };
            $scope.nextActivityGroup = function (currentIndex) {
                currentIndex = currentIndex + 1;
                $scope.currentActivityGroupIndex = currentIndex;
                if (currentIndex <= ($scope._tryoutDetail.ActivityGroup.length - 1)) {
                    $scope.switchActivityGroupTab($scope._tryoutDetail.ActivityGroup[$scope.currentActivityGroupIndex].Id);
                    $scope.currentActivityGroupId = $scope._tryoutDetail.ActivityGroup[$scope.currentActivityGroupIndex].Id;
                } else {
                    $scope.currentActivityGroupIndex = 0;
                    $scope.switchActivityGroupTab($scope._tryoutDetail.ActivityGroup[$scope.currentActivityGroupIndex].Id);
                    $scope.currentActivityGroupId = $scope._tryoutDetail.ActivityGroup[$scope.currentActivityGroupIndex].Id;
                }
                setTimeout(function () {
                    $('.activity-section-accr-body').css({ 'display': 'block' });
                    $('.activity-section-accr-body').css({ 'display': 'block' });
                    $('.activity-section-accr-header').find('i.fa').removeClass('fa-chevron-up').addClass('fa-chevron-down ');
                }, 1000);
            };
            $scope.prevActivityGroup = function (currentIndex) {
                currentIndex = currentIndex - 1;
                if (currentIndex < 0) {
                    $scope.currentActivityGroupIndex = $scope._tryoutDetail.ActivityGroup.length - 1;
                    $scope.switchActivityGroupTab($scope._tryoutDetail.ActivityGroup[$scope.currentActivityGroupIndex].Id);
                    $scope.currentActivityGroupId = $scope._tryoutDetail.ActivityGroup[$scope.currentActivityGroupIndex].Id;
                } else {
                    $scope.currentActivityGroupIndex = currentIndex;
                    $scope.switchActivityGroupTab($scope._tryoutDetail.ActivityGroup[$scope.currentActivityGroupIndex].Id);
                    $scope.currentActivityGroupId = $scope._tryoutDetail.ActivityGroup[$scope.currentActivityGroupIndex].Id;
                }
                setTimeout(function () {
                    $('.activity-section-accr-body').css({ 'display': 'block' });
                    $('.activity-section-accr-body').css({ 'display': 'block' }); setModel.CurrentSetVal
                    $('.activity-section-accr-header').find('i.fa').removeClass('fa-chevron-up').addClass('fa-chevron-down ');
                }, 1000);
            };
            var getColorCodes = function () {
                API.get('/OrgSettings/GetPlayerEvaluationScoreSettings/' + eventMetaId, { ShowLoader: true }).then(function (data) {
                    var colorList = [{ EvaluationColor: '#000', EvaluationPoint: 0, DisplayText: 'N/A' }];
                    angular.forEach(data['ScoreColorList'], function (obj, key) {
                        colorList.push({ EvaluationColor: obj.EvaluationColor, EvaluationPoint: obj.EvaluationPoint, DisplayText: obj.EvaluationPoint });
                    });
                    data['ScoreColorList'] = colorList;
                    $scope.scoreSetting = data;
                });
            }
            if (eventMetaId && eventMetaId != '0') {
                getPlayerDetail();
                getColorCodes();
            }
            var getMaxOrder = function (activitySets) {
                var max = activitySets[0].SetOrder;
                for (i = 0; i < activitySets.length; i++) {
                    if (activitySets[i].SetOrder > max) {
                        max = activitySets[i].SetOrder;
                    }
                }
                return (max + 1);
            }

            var _isOverwrite = false;

            $scope._logActivityDataRecallCancel = function () {
                _isOverwrite = false;
                $('#confirmAlertModal').modal('hide');
            }

            $scope._logActivityDataRecallOk = function () {
                _isOverwrite = true;
                $scope._logActivityData();
                $('#confirmAlertModal').modal('hide');
            }


            $scope._logActivityData = function () {
                if (!tryoutId || tryoutId === '0') {
                    return;
                }
                var _measureValue = '', _measureValue2 = '', _measureValue3 = '';

                if ($scope._selectedActivity.MeasurementUnit == 'Yes/No') {
                    if ($scope.yesNo.isYesNoMeasuredValue) {
                        _measureValue = 1;
                    } else {
                        _measureValue = 0;
                    }
                } else {
                    _measureValue = $scope._selectedActivity.MeasuredValue;
                }

                if ($scope._selectedActivity.MeasurementUnit2 == 'Yes/No') {
                    if ($scope.yesNo.isYesNoMeasuredValue2) {
                        _measureValue2 = 1;
                    } else {
                        _measureValue2 = 0;
                    }
                } else {
                    _measureValue2 = $scope._selectedActivity.MeasuredValue2;
                }

                if ($scope._selectedActivity.MeasurementUnit3 == 'Yes/No') {
                    if ($scope.yesNo.isYesNoMeasuredValue3) {
                        _measureValue3 = 1;
                    } else {
                        _measureValue3 = 0;
                    }
                } else {
                    _measureValue3 = $scope._selectedActivity.MeasuredValue3;
                }


                var model = {};
                if ($scope._selectedActivity.UseSet) {
                    model.TryoutId = tryoutId;
                    model.PBTemplateActivityId = $scope._selectedActivity.ActivityId;
                    model.MeasuredValue = _measureValue;
                    model.MeasuredValue2 = _measureValue2;
                    model.MeasuredValue3 = _measureValue3;
                    model.Reps = $scope._selectedActivity.Reps || 1;
                    model.Strikes = 0;
                    model.Balls = 0;
                    model.AccuracyValue = 0;
                    model.HasAccuracy = false;
                    model.Duration = 0;
                    model.SetOrder = ($scope._selectedActivity.AllowMultiRepsMeasurement == true) ? $scope.setModel.CurrentSetVal : 1;
                    model.Overwrite = _isOverwrite;
                }
                else {
                    model.TryoutId = tryoutId;
                    model.PBTemplateActivityId = $scope._selectedActivity.ActivityId;
                    model.Reps = $scope._selectedActivity.Reps || 1;
                    model.MeasuredValue = _measureValue;
                    model.MeasuredValue2 = _measureValue2;
                    model.MeasuredValue3 = _measureValue3;
                    model.Strikes = $scope._selectedActivity.HasAccuracy ? $scope._selectedActivity.Strikes : 0;
                    model.Balls = $scope._selectedActivity.HasAccuracy ? $scope._selectedActivity.Balls : 0;
                    model.AccuracyValue = $scope._selectedActivity.HasAccuracy || 0;
                    model.HasAccuracy = false;
                    model.Duration = 0;
                }

                API.post('/ProgramBuilder/PlayerActivityMeasurementLog', JSON.stringify(model), {
                    ShowLoader: true,
                    HideSuccessMsgForMsgCodes: ["DUP"]
                }).then(function (data) {

                    // alert(JSON.stringify(data));

                    if (data && data.MsgCode == 'DUP') {
                        var confirmMsz = '';
                        if (data && data.Message.length > 0) {
                            confirmMsz = data.Message[0].Value;
                        } else {
                            confirmMsz = "You have already logged measurements for give set & rep";
                        }
                        var confirmMessageHtml = '';
                        confirmMessageHtml = "<div style='font-size:14px;'>" + confirmMsz + ".</div> <span><br/></span> <div style='font-size:14px;'>Do you want to replace that log?</div>";// data.Message[0].Value + ',' + 'Do you want to replace with current measurement?';


                        //confirm(confirmMessageHtml, function (done) {
                        //    if (done) {
                        //        _isOverwrite = true;
                        //        $scope._logActivityData();
                        //    } else {
                        //        _isOverwrite = false;
                        //    }
                        //}, {
                        //        "buttons": {
                        //            "done": "Yes",
                        //            "cancel": "No",
                        //            "isDelete": false
                        //        }
                        //    });


                        var confirmMsg = confirmMessageHtml;

                        var okCancelBtn = "";
                        okCancelBtn = '<div Id="saveBtnAppend"><span class="custom-action-btn btn-ok"';
                        okCancelBtn += "ng-click=_logActivityDataRecallOk()";
                        okCancelBtn += "> Ok</span></div>  <span class='btn-cancel' data-dismiss='modal' id='btn-cancelId' ng-click='_logActivityDataRecallCancel();'>Cancel</span> ";

                        $("#messageBodyId").html("").append(confirmMsg);
                        $("#OkCancelBtnId").html("").append(okCancelBtn);
                        $compile($("#confirmAlertModal").contents())($scope);
                        $('#confirmAlertModal').modal('show');


                    } else {
                        _isOverwrite = false;
                        getActivityDetailByTab($scope.currentActivityGroupId);
                        $timeout(function () {
                            groupCurrentLog();
                        }, 1000);
                    }

                    if (!$scope._selectedActivityData.IsComplete && !$scope._selectedActivityData.IsSkipped) {
                        if ($scope._isUpdateBtn || $scope._isSaveBtn) {
                            $timeout(function () {
                                initSlider.closeSlider();
                            }, 1000);
                        }
                    }

                }, function (data) {
                    if (!$scope._currentSelectedActivity.AllowNegativeMeasurement1) {
                        $scope._selectedActivityData.MeasuredValue = '';
                    }
                    if (!$scope._currentSelectedActivity.AllowNegativeMeasurement2) {
                        $scope._selectedActivityData.MeasuredValue2 = '';
                    }
                    if (!$scope._currentSelectedActivity.AllowNegativeMeasurement3) {
                        $scope._selectedActivityData.MeasuredValue3 = '';
                    }
                });
            };
            $scope._activity = {};
            $scope._previewActivity = function (ptActivityId) {
                if (ptActivityId) {
                    API.get('/activitybuilder/ProgramTemplateActivityGetDetails/' + ptActivityId, { ShowLoader: true }).then(function (data) {
                        if (data && data.Data) {
                            $scope._tempActivitySportId = 0;
                            if (data["Data"].ActivitySportIds && data["Data"].ActivitySportIds.length > 0) {
                                $scope._tempActivitySportId = data["Data"].ActivitySportIds[0];
                            }
                            data["Data"].ActivityAgeGroupIds = (data["Data"].ActivityAgeGroupIds === null) ? [] : data["Data"].ActivityAgeGroupIds;
                            $scope._activity = data["Data"];
                        }
                    });
                }
            };
            $scope.videoUrlPath = '';
            $scope.VideoUrlYoutube = '';
            $scope.imgs = [];

            $scope._markAsCompleteOk = function (isComplete) {
                $('#confirmAlertModal').modal('hide');
                API.post('/Scheduler/SetEvaluationComplete/' + tryoutId + '/' + isComplete, { ShowLoader: true }).then(function (res) {
                    $scope._tryoutDetail.IsEvaluationComplete = isComplete;
                    $scope._tryoutDetail.CompletedDate = res.Data || '';
                    getEventDetailById();
                    if (isComplete) {
                        $timeout(function () {
                            $scope.goToEventDetailPage();
                        }, 1000);
                    }
                });
            }

            $scope._markAsComplete = function (isComplete) {
                if (!tryoutId || tryoutId === '0') {
                    return;
                }
                var confirmMsg = "Do you want to set this program as complete?";
                var okBtn = "";

                okBtn = '<span class="custom-action-btn btn-ok"';
                okBtn += "ng-click=_markAsCompleteOk(" + "'" + isComplete + "'" + ")";
                okBtn += "> Ok</span>";

                $("#messageBodyId").html("").append(confirmMsg);
                $("#saveBtnAppend").html("").append(okBtn);
                $compile($("#confirmAlertModal").contents())($scope);
                $('#confirmAlertModal').modal('show');
            };

            var countDecimals = function (value) {
                if (Math.floor(value) === value) return 0;
                return value.toString().split(".")[1].length || 0;
            }

            $scope.isNumberKey = function (val, Type, dUnit) {
                console.log(val);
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
                            $scope._selectedActivity[Type] = prevVal;
                        }
                    }
                }

            };

            $scope._skipCurrentActivity = function () {
                var activityId = $scope._selectedActivity.ActivityId;
                API.post('/Scheduler/SetActivitySkip/' + tryoutId + '/' + activityId + '/' + true, { ShowLoader: true }).then(function (data) {
                    getActivityDetailByTab($scope.currentActivityGroupId);
                    $('#programWiseSetId .fixed-footer').show();

                    $('#activityDetail .fixed-footer').hide();

                    $timeout(function () {
                        initSlider.closeSlider();
                    }, 1000);

                });
            };
            $scope._undoSkippedCurrentActivity = function () {
                var activityId = $scope._selectedActivity.ActivityId;
                API.post('/Scheduler/SetActivitySkip/' + tryoutId + '/' + activityId + '/' + false, { ShowLoader: true }).then(function (data) {
                    getActivityDetailByTab($scope.currentActivityGroupId);
                });
            };
            $scope._setAsCompleteCurrentActivity = function () {
                var activityId = $scope._selectedActivity.ActivityId;
                API.post('/Scheduler/PlayerActivitySetAsComplete/' + tryoutId + '/' + activityId + '/' + true, { ShowLoader: true }).then(function (data) {
                    getActivityDetailByTab($scope.currentActivityGroupId);
                    $('#programWiseSetId .fixed-footer').show();

                    $('#activityDetail .fixed-footer').hide();
                    $timeout(function () {
                        initSlider.closeSlider();
                    }, 1000);
                });
            };
            $scope._setAsIncompleteCurrentActivity = function () {
                var activityId = $scope._selectedActivity.ActivityId;
                API.post('/Scheduler/PlayerActivitySetAsComplete/' + tryoutId + '/' + activityId + '/' + false, { ShowLoader: true }).then(function (data) {
                    getActivityDetailByTab($scope.currentActivityGroupId);
                });
            };


            var loadImage = function (images) {
                $scope.imgs = [];
                for (var i = 0; i < images.length; i++) {
                    $scope.imgs.push(images[i].FilePathUrl);
                }
                $scope._currentActivityImg = "";
                $scope._currentActivityImg = $scope.imgs[0];
            };

            $scope.showSelectedImg = function (item) {
                if (item) {
                    $scope._currentActivityImg = "";
                    $scope._currentActivityImg = item;
                }
            };
            var loadVideo = function (videos) {
                $("#videoPreview").html("");
                if (videos[0].IsUrl) {

                    if (videos[0].FileUrl.indexOf('http') == -1) {
                        try {
                           // PPN.openLinkInDefBrowser('https://' + videos[0].FileUrl);
                            var sendToObj = {
                                FunctionName: "openLinkInDefBrowser",
                                EventMetaId: "",
                                EventTitle: "",
                                SurveyId: "",
                                Url: 'https://' + videos[0].FileUrl,
                            };
                            PPN.exitWebView(JSON.stringify(sendToObj));
                        }
                        catch (e) {
                        }
                    } else {
                        //PPN.openLinkInDefBrowser(videos[0].FileUrl);
                        var obj = {
                            FunctionName: "openLinkInDefBrowser",
                            EventMetaId: "",
                            EventTitle: "",
                            SurveyId: "",
                            Url:videos[0].FileUrl,
                            IsFromPushNotification: window.isFromPushNotification || ""
                        };
                        PPN.exitWebView(JSON.stringify(obj));
                    }
                }
                if (videos !== null && videos.length > 0 && videos[0].IsUrl == false) {
                    $scope.videoUrlPath = videos[0].FilePathUrl;
                    var htmlVideo = "<video width='100%' controls> <source src='" + $scope.videoUrlPath + "' type='video/mp4'></video>";
                    $timeout(function () {
                        $("#videoPreview").append(htmlVideo);
                        initSlider.callSlider('#activityVideo');
                    }, 500);
                }
            };
            $scope.showVideo = function (VideoPath) {
                loadVideo(VideoPath);
            };

            $scope.showImage = function (images) {
                $scope._currentActivityImg = "";
                loadImage(images);
                initSlider.callSlider('#activityImage');
            };

            $scope.activityMeasurementDeleteOk = function (pbTemplateActivityId, activitySetId) {
                API.delete('/Scheduler/PlayerActivityMeasurementDelete/' + tryoutId + '/' + pbTemplateActivityId + '/' + activitySetId, { ShowLoader: true }).then(function (data) {
                    getActivityDetailByTab($scope.currentActivityGroupId);
                    $timeout(function () {
                        $scope.pastLog();
                    }, 1000);
                })
                $('#confirmAlertModal').modal('hide');
            };

            $scope.activityMeasurementDelete = function (item) {
                var pbTemplateActivityId = $scope._selectedActivityData.ActivityId;
                var activitySetId = 0;
                if ($scope._selectedActivityData.UseSet) {
                    activitySetId = item.ActivitySetId;
                } else {
                    activitySetId = 0;
                }

                var confirmMsg = "Are you sure want to delete?";
                var okBtn = "";

                okBtn = '<span class="custom-action-btn btn-ok"';
                okBtn += "ng-click=activityMeasurementDeleteOk(" + "'" + pbTemplateActivityId + "'" + "" + "," + "" + "'" + activitySetId + "'" + ")";
                okBtn += "> Delete</span>";

                $("#messageBodyId").html("").append(confirmMsg);
                $("#saveBtnAppend").html("").append(okBtn);
                $compile($("#confirmAlertModal").contents())($scope);
                $('#confirmAlertModal').modal('show');
            };

            $scope.activityMeasurementDeleteUseSetFalseCaseOk = function (pbTemplateActivityId) {

                API.delete('/Scheduler/PlayerActivityMeasurementDeleteUseSetFalseCase/' + tryoutId + '/' + pbTemplateActivityId, { ShowLoader: true }).then(function (data) {
                    getActivityDetailByTab($scope.currentActivityGroupId);
                })
            };


            $scope.activityMeasurementDeleteUseSetFalseCase = function () {
                var pbTemplateActivityId = $scope._selectedActivityData.ActivityId;
                //confirm('Are you sure want to delete?', function (done) {
                //    if (done) {
                //        API.delete('/Scheduler/PlayerActivityMeasurementDeleteUseSetFalseCase/' + tryoutId + '/' + pbTemplateActivityId, { ShowLoader: true }).then(function (data) {
                //            getActivityDetailByTab($scope.currentActivityGroupId);
                //        })
                //    }
                //}, {
                //        //"title": "Demo Confirm",
                //        "buttons": {
                //            "done": "Delete",
                //            "cancel": "Cancel",
                //            "isDelete": true
                //        }
                //    });

                var confirmMsg = "Are you sure want to delete?";
                var okBtn = "";

                okBtn = '<span class="custom-action-btn btn-ok"';
                okBtn += "ng-click=activityMeasurementDeleteUseSetFalseCaseOk(" + "'" + pbTemplateActivityId + "'" + ")";
                okBtn += "> Delete</span>";

                $("#messageBodyId").html("").append(confirmMsg);
                $("#saveBtnAppend").html("").append(okBtn);
                $compile($("#confirmAlertModal").contents())($scope);
                $('#confirmAlertModal').modal('show');
            };

            // Scheduler/SetProgramSkip/{tryoutId}/{skip}

            $scope.setProgramSkipOk = function (val) {
                API.post('/Scheduler/SetProgramSkip/' + tryoutId + '/' + val, { ShowLoader: true }).then(function () {
                    getPlayerDetail();
                });
            };

            var setProgramSkip = function (val) {
                var message = "";
                if (val) {
                    message = 'Do you want to Skip Program?';
                } else {
                    message = 'Do you want to Undo Skip Program?';
                }

                var confirmMsg = message;
                var okBtn = "";

                okBtn = '<span class="custom-action-btn btn-ok"';
                okBtn += "ng-click=setProgramSkipOk(" + "'" + val + "'" + ")";
                okBtn += "> Ok</span>";

                $("#messageBodyId").html("").append(confirmMsg);
                $("#saveBtnAppend").html("").append(okBtn);
                $compile($("#confirmAlertModal").contents())($scope);
                $('#confirmAlertModal').modal('show');


                //confirm(message, function (done) {
                //    if (done) {
                //        API.post('/Scheduler/SetProgramSkip/' + tryoutId + '/' + val, { ShowLoader: true }).then(function () {
                //            getPlayerDetail();
                //        });
                //    }
                //}, {
                //        //"title": "Demo Confirm",
                //        "buttons": {
                //            "done": "Ok",
                //            "cancel": "Cancel"
                //        }
                //    });
            };
            $scope._setProgramSkip = function () {
                setProgramSkip(true);
            };
            $scope._setUndoProgramSkip = function () {
                setProgramSkip(false);
            };

            $scope.downloadInstructionFile = function (instructionPath) {
                PPN.downloadResource(instructionPath[0].FilePathUrl, instructionPath[0].FileName);
            };
            //Survey
            $scope._openSurveyForm = function (surveyId, eventMetaId, eventTitle) {
                try {
                    PPN.goToSurvey(eventMetaId, surveyId);
                } catch (e) { }
            };


            function dmyOrdA(a, b) { return myDate(a) - myDate(b); };
            function dmyOrdD(a, b) { return myDate(b) - myDate(a); };
            function myDate(s) { var a = s.split(/-|\//); return new Date(a[2], a[1] - 1, a[0]); };
            //current activity log group

            $scope._currentLogDates = [];
            var groupCurrentLog = function () {
                //  $scope._currentLogDates = [];
                var _tempList = [];
                angular.copy($scope._selectedActivityData.ActivitySets, _tempList);
                var tempCurrentLogDates = [];
                for (var i = 0; i < _tempList.length; i++) {
                    if (tempCurrentLogDates.indexOf(moment.utc(_tempList[i].LoggedDate).format("MM/DD/YYYY")) < 0) {
                        var formatedDate = moment.utc(_tempList[i].LoggedDate).format("MM/DD/YYYY");
                        tempCurrentLogDates.push(formatedDate);
                    }
                };
                var listOfCurrentFromattedLogDate = [];
                for (var i = 0; i < tempCurrentLogDates.length; i++) {
                    var arrayDate = tempCurrentLogDates[i].split('/');
                    var dateStr = arrayDate[1] + "-" + arrayDate[0] + "-" + arrayDate[2]; //DD-MM-YYYY
                    listOfCurrentFromattedLogDate.push(dateStr);
                };
                listOfCurrentFromattedLogDate.sort(dmyOrdD);
                var finalCurrentLodDateList = [];
                for (var i = 0; i < listOfCurrentFromattedLogDate.length; i++) {
                    var arrayDate = listOfCurrentFromattedLogDate[i].split('-');
                    var strDate = arrayDate[1] + '/' + arrayDate[0] + '/' + arrayDate[2]; //MM/DD/YYYY
                    finalCurrentLodDateList.push(strDate);
                };
                $scope._currentLogDates = finalCurrentLodDateList;
            };

            $scope.getCurrentLogDataByDate = function (date) {
                var arrayDate = date.split('/');
                var tempDate = arrayDate[2] + '-' + arrayDate[0] + '-' + arrayDate[1];//YYYY-MM-DD
                try {
                    var data = global.getMatchedListByProperty($scope._selectedActivityData.ActivitySets, 'LoggedDate', tempDate);
                    return data;
                } catch (e) {
                    return [];
                }
            };

            //Past Log  
            $scope._pastLogList = [];
            var date = new Date();
            $scope.month = date.getMonth() + 1;
            $scope.year = date.getFullYear();

            $scope._startDate = '';
            $scope._endDate = '';
            $scope.setStartDateAndEndDate = function () {
                var lastDay = new Date(parseInt($scope.year), parseInt($scope.month), 0);
                $scope._startDate = 01 + '/' + 01 + '/' + ($scope.year - 1);
                $scope._endDate = moment(lastDay.toString()).format('MM/DD/YYYY');
            };

            $scope._playerActivityLogData = [];
            $scope.setStartDateAndEndDate();

            $scope.getLogDataByDate = function (date) {
                try {
                    return global.getMatchedListByProperty($scope._pastLogList, 'ActivityMeasuredDate', date);
                } catch (e) {
                    return [];
                }
            };


            $scope.getPastLog = function () {
                $scope.getActivityLogDataBeetWeenDate = function () {

                    var d = new Date();
                    //d.setDate(d.getDate() - 1);
                    var lastDay = new Date(parseInt(d.getFullYear()), parseInt(d.getMonth()) + 1, 0);

                    var getModel = {};
                    var activityId = $scope._selectedActivityData.ActivityMasterId.toString();

                    getModel.FromDate = $scope._startDate;
                    getModel.ToDate = moment(lastDay.toString()).format('MM/DD/YYYY'), //moment(d.toString()).format('MM/DD/YYYY');
                        getModel.UserId = _userId;
                    getModel.PBActivityIds = activityId;
                    getModel.SportsId = $scope._evtData.EventSportsId;

                    $scope._playerActivityLogData = [];
                    API.getWithParams('/report/PlayerActivityLogReport', getModel).then(function (data) {
                        var data = data.Data;
                        if (data && data.length) {
                            $scope._playerActivityLogData = data; // addWeekAndDayNumber(data);
                            $scope._pastLogList = [];

                            angular.copy($scope._playerActivityLogData, $scope._pastLogList);

                            //if ($scope._selectedActivityData && $scope._selectedActivityData.ActivitySets.length) {
                            //    var currentActivitySetId = $scope._selectedActivityData.ActivitySets[$scope._selectedActivityData.ActivitySets.length - 1].ActivitySetId;
                            //    var index = global.functiontofindIndexByKeyValue($scope._pastLogList, "PlayerActivitySetId", currentActivitySetId);

                            //    if (index != null) {
                            //        $scope._pastLogList.splice(index, 1);
                            //    }
                            //}
                            $scope._logDates = [];
                            for (var i = 0; i < $scope._pastLogList.length; i++) {
                                $scope._pastLogList[i].ActivityMeasuredDate = moment.utc($scope._pastLogList[i].ActivityMeasuredDate).format("MM/DD/YYYY");
                                if ($scope._logDates.indexOf(moment.utc($scope._pastLogList[i].ActivityMeasuredDate).format("MM/DD/YYYY")) < 0) {
                                    var formatedDate = moment.utc($scope._pastLogList[i].ActivityMeasuredDate).format("MM/DD/YYYY");
                                    //var arrayDate = formatedDate.split('/');
                                    //var currentDate=new Date();
                                    $scope._logDates.push(formatedDate);
                                }
                                $scope._pastLogList[i].ActivityMeasuredDate = moment.utc($scope._pastLogList[i].ActivityMeasuredDate).format("MM/DD/YYYY");
                            };

                            var listOfFromattedLogDate = [];
                            for (var i = 0; i < $scope._logDates.length; i++) {
                                var arrayDate = $scope._logDates[i].split('/');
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
                }; $scope.getActivityLogDataBeetWeenDate();
            };

            $scope.pastLog = function () {
                $scope.getPastLog();
            };

            //End Past Log

            $scope.goToEventDetailPage = function () {
                $location.path('/eventdetail/' + $routeParams.eventMetaId);
            };
            $scope.callAccordion = function (id) {
                $(id).find('.survey-info-section-down-up >span.svg-img').toggleClass('svg-down-arrow-w-img svg-up-arrow-w-img');
                $(id).parents('.activity-section-accr').find('.activity-section-accr-body').stop().slideToggle(400);
            }

            //PbTemplate coach summary
            var initPbTemplateSummary = function () {
                $scope.pbTemplateStrength = "";
                $scope.pbTemplateWeakness = "";
                $scope.pbTemplateActionPlan = "";
            }
            initPbTemplateSummary();
            var getPbTemplateCoachSummary = function (tryoutId) {
                API.get("/ProgramBuilder/GetPbTemplateCoachSummary/" + tryoutId).then(function (data) {
                    initPbTemplateSummary();
                    if (data.Data) {
                        $scope.pbTemplateStrength = data.Data.Strength;
                        $scope.pbTemplateWeakness = data.Data.Weakness;
                        $scope.pbTemplateActionPlan = data.Data.ActionPlan;
                    }
                });
            }

        }]);


})(angular.module('MobileViewModule'));