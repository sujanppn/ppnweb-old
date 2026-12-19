(function (module) {

    module.controller('MvProgramExecuteCoachV2Ctrl', ['$scope', '$http', '$routeParams', '$location', 'API', '$rootScope', '$timeout', 'groupEventDataService', '$filter', 'sharedEventDataService', 'sharedDataService', '$compile',
        function ($scope, $http, $routeParams, $location, API, $rootScope, $timeout, groupEventDataService, $filter, sharedEventDataService, sharedDataService, $compile) {

            $scope.userType = window.GlbUserType ? window.GlbUserType.toLowerCase() : "";
            $scope.isCoachAdmin = false;
            $scope.isCoachExecutive = false;
            $scope.isCoach = false;
            $scope.isPlayer = false;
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

            var _orgId = 0;
            $scope._tryoutDetail = {};

            $scope._isUpdateBtn = false;
            $scope._isSaveBtn = false;
           
            $scope.OverallAverageEvalScore = 0;

            var eventMetaId = $routeParams.eventMetaId;
            var _pbTemplateId = $routeParams.pbTemplateId;


            if (window.GlbOrganizationId && window.GlbOrganizationId !== '0') {
                _orgId = window.GlbOrganizationId;
            } else {
                //for browser ..
                if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                    _orgId = localStorage['_OrgId'];
                }
            }
            $scope._setHeaderProgramType = '';
            $scope._setHeaderActivityType = '';

            $scope._minimumV = '';
            $scope._minimumV2 = '';
            $scope._minimumV3 = '';

            $scope.yesNo = {};

            $scope.yesNo.isYesNoMeasuredValue = false;
            $scope.yesNo.isYesNoMeasuredValue2 = false;
            $scope.yesNo.isYesNoMeasuredValue3 = false;

            $scope.detailParams = {
                EventMetaId: $routeParams.eventMetaId,
                OwnerOrganizationId: _orgId,
                UserTimezone: GlbUserTimeZoneOffSet,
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
                    AllInvitees: ($scope._evtData.IsSignUpRequired == false) ? true : false,
                    ShowAll: true
                };
                API.getWithParams('/scheduler/TryoutPlayerGet', filterOptions, { ShowLoader: true }).then(function (data) {
                    if (data && data.Data) {
                        data = data.Data;
                        $scope.tryoutPlayerList = data['TryoutPlayers'];
                        for (var i = 0; i < $scope.tryoutPlayerList.length; i++) {
                            $scope.tryoutPlayerList[i].Alphabet = ($scope.tryoutPlayerList[i].FullName.charAt(0)).toUpperCase();
                        }
                        if ($scope.tryoutPlayerList.length > 0) {
                            $scope._currentPlayerData = {};
                            $scope._currentPlayerData = $scope.tryoutPlayerList[0];
                            $scope._currentPlayerIndex = 0;

                            // getPlayerDetail($scope.tryoutPlayerList[0].UserId);
                        }
                        getOverallAverageEvalScore($scope.tryoutPlayerList[0].TryOutId);                        
                    }
                });

            };

            var getOverallAverageEvalScore = function (tryOutId) {
                API.get('/scheduler/GetOverallAverageEvalScore/?tryoutid='+ tryOutId ,  { ShowLoader: true }).then(function (data) {
                    if (data) {
                        $scope.OverallAverageEvalScore = data.Data;                        
                    }
                });
            };

            var getEventDetailById = function () {
                API.getWithParams('/Scheduler/GetEventDetailByIdMobileView', $scope.detailParams, { ShowLoader: true }).then(function (data) {
                    if (data && data != undefined) {
                        //  $scope._tryoutDetail = data;
                        $scope._evtData = data;
                        $scope._setHeaderProgramType = $scope._evtData.ProgramTypeCode;
                        getTryoutPlayerList();

                    }
                });
            };

            var _evtData = sharedEventDataService.getData();

            if (!global.isEmpty(_evtData)) {
                $scope._evtData = _evtData;
                $scope._setHeaderProgramType = $scope._evtData.ProgramTypeCode;
                getTryoutPlayerList();
            } else {
                getEventDetailById();
            }


            $scope.programDetails = {};
            $scope._listOfActivityGroup = [];
            $scope.currentActivityGroup = {};
            $scope._currentActivityGroupWiseSectionsAndActivityes = {};

            $scope._currentActivityGroupIndex = 0;

            var getPbTemplateDetail = function () {
                API.get("/programbuilder/GetDetails/" + _pbTemplateId + "/" + false + "/" + 0 + "/" + eventMetaId, { ShowLoader: true }).then(function (data) {
                    if (data.Data) {
                        angular.copy(data.Data, $scope.programDetails);
                        angular.copy(data.Data.ActivityGroupJson, $scope._listOfActivityGroup);
                        $scope._currentActivityGroupIndex = 0;
                        $scope.currentActivityGroupSectionAndActivity();
                    }
                });
            }
            getPbTemplateDetail();

            $scope.currentActivityGroupSectionAndActivity = function () {
                angular.copy($scope._listOfActivityGroup[$scope._currentActivityGroupIndex], $scope.currentActivityGroup);
                $scope._currentActivityGroupWiseSectionsAndActivityes = {};
                $scope._currentActivityGroupWiseSectionsAndActivityes = global.getMatchedPropertyByProperty($scope.programDetails.ActivitiesJson, "ActivityGroupId", $scope.currentActivityGroup.Id, null);
            };

            $scope.nextActivityGroup = function () {
                var lengthOfActivityGroup = $scope._listOfActivityGroup.length;
                $scope._currentActivityGroupIndex++;
                if ($scope._currentActivityGroupIndex > (lengthOfActivityGroup - 1)) {
                    $scope._currentActivityGroupIndex = 0;
                    $scope.currentActivityGroupSectionAndActivity();
                } else {
                    $scope.currentActivityGroupSectionAndActivity();
                }
            };
            $scope.prevActivityGroup = function () {
                var lengthOfActivityGroup = $scope._listOfActivityGroup.length;
                $scope._currentActivityGroupIndex--;
                if ($scope._currentActivityGroupIndex < 0) {
                    $scope._currentActivityGroupIndex = (lengthOfActivityGroup - 1);
                    $scope.currentActivityGroupSectionAndActivity();
                } else {
                    $scope.currentActivityGroupSectionAndActivity();
                }
            };

            $scope._currentPlayerData = {};
            $scope._currentPlayerIndex = 0;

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
                    AllInvitees: ($scope._evtData.IsSignUpRequired == false) ? true : false,
                    ShowAll: true
                };
                API.getWithParams('/scheduler/TryoutPlayerGet', filterOptions, { ShowLoader: true }).then(function (data) {
                    if (data && data.Data) {
                        data = data.Data;
                        $scope.tryoutPlayerList = data['TryoutPlayers'];
                        for (var i = 0; i < $scope.tryoutPlayerList.length; i++) {
                            $scope.tryoutPlayerList[i].Alphabet = ($scope.tryoutPlayerList[i].FullName.charAt(0)).toUpperCase();
                        }
                        if ($scope.tryoutPlayerList.length > 0) {
                            $scope._currentPlayerData = {};
                            $scope._currentPlayerData = $scope.tryoutPlayerList[0];
                            $scope._currentPlayerIndex = 0;
                            // getPlayerDetail($scope.tryoutPlayerList[0].UserId);
                        }
                    }
                });
            }; //getTryoutPlayerList();

            $scope._minimumV = '';
            $scope._minimumV2 = '';
            $scope._minimumV3 = '';

            $scope.isYesNoMeasuredValue = false;
            $scope.isYesNoMeasuredValue2 = false;
            $scope.isYesNoMeasuredValue3 = false;

            $scope._isShowSetCounter = false;
            $scope.setModel = {};
            $scope.setModel.CurrentSetVal = 1;

            $scope._currentSelectedActivity = {};

            $scope._attendeesNotFountOk = function () {
                $('#confirmAlertModal').modal('hide');
            }

            $scope._currentActivitySelect = function (item) {

                $scope._isUpdateBtn = false;
                $scope._isSaveBtn = false;

                if ($scope.tryoutPlayerList.length > 0) {
                    $scope._currentSelectedActivity = {};
                    $scope._currentSelectedActivity = item;

                    if ($scope._currentSelectedActivity.AllowNegativeMeasurement1) {
                        $scope._minimumV = '';
                    } else {
                        $scope._minimumV = 0;
                    }

                    if ($scope._currentSelectedActivity.AllowNegativeMeasurement2) {
                        $scope._minimumV2 = '';
                    } else {
                        $scope._minimumV2 = 0;
                    }

                    if ($scope._currentSelectedActivity.AllowNegativeMeasurement3) {
                        $scope._minimumV3 = '';
                    } else {
                        $scope._minimumV3 = 0;
                    }

                    if ($scope._currentSelectedActivity.AllowMultiRepsMeasurement) {
                        $scope._isShowSetCounter = true;
                    } else {
                        $scope._isShowSetCounter = false;
                    }

                    getPbTemplateCoachSummary($scope._currentPlayerData.TryOutId);

                    getCurrentSelectedActivityData();
                } else {

                    var confirmMsg = "Attendees not found.";
                    var okBtn = "";

                    okBtn = '<span class="custom-action-btn btn-ok"';
                    okBtn += "ng-click=_attendeesNotFountOk()";
                    okBtn += ">Ok</span>";

                    $('#btn-cancelId').hide();

                    $("#messageBodyId").html("").append(confirmMsg);
                    $("#saveBtnAppend").html("").append(okBtn);
                    $compile($("#confirmAlertModal").contents())($scope);
                    $('#confirmAlertModal').modal('show');
                }
            };

            var getMaxSetOrder = function (arr) {
                if (!arr || !arr.length) {
                    return 0;
                }
                else {
                    return Math.max.apply(Math, arr.map(function (o) { return o.SetOrder; }));
                }

            }

            $scope._selectedActivity = {};
            $scope._selectedActivityData = {};

            var getCurrentSelectedActivityData = function () {
                var model = {};
                model.TryoutId = $scope._currentPlayerData.TryOutId;
                model.PBTemplateActivityid = $scope._currentSelectedActivity.PBTemplateActivityId;
                API.getWithParams("/Scheduler/GetPlayerEvaluationByPBTemplateActivityid", model, { ShowLoader: true }).then(function (data) {
                    var data = data.Data;
                    $scope._setHeaderActivityType = data.ActivityTypeName;
                    $scope._selectedActivityData = {};

                    //set order max value
                    var maxSetOrder = getMaxSetOrder(data.ActivitySets);
                    if (!maxSetOrder) {
                        $scope.setModel.CurrentSetVal = 1;
                    }
                    else {
                        $scope.setModel.CurrentSetVal = maxSetOrder + 1;
                    }
                    data.Reps = 1;

                    //if ($scope.currentActivity.Sets && !$scope.executedActivity.AllowMultiRepsMeasurement) {
                    //    //data.Sets = $scope.currentActivity.Sets + 1;
                    //    data.Reps = $scope.currentActivity.Reps;
                    //}

                    //if ($scope._isShowSetCounter) {
                    //    $scope.setModel.CurrentSetVal = 1;
                    //}

                    angular.copy(data, $scope._selectedActivity);
                    angular.copy(data, $scope._selectedActivityData);

					if ($scope._selectedActivityData.UseSet) {
                        //$scope._selectedActivityData.MeasuredValue = '';
                        //$scope._selectedActivityData.MeasuredValue2 = '';
                        //$scope._selectedActivityData.MeasuredValue3 = '';
                    } else {
                        //$scope._selectedActivityData.MeasuredValue = ($scope._selectedActivityData.MeasuredValue && $scope._selectedActivityData.MeasuredValue != '0') ? $scope._selectedActivityData.MeasuredValue : '';
                        //$scope._selectedActivityData.MeasuredValue2 = ($scope._selectedActivityData.MeasuredValue2 && $scope._selectedActivityData.MeasuredValue2 != '0') ? $scope._selectedActivityData.MeasuredValue2 : '';
                        //$scope._selectedActivityData.MeasuredValue3 = ($scope._selectedActivityData.MeasuredValue3 && $scope._selectedActivityData.MeasuredValue3 != '0') ? $scope._selectedActivityData.MeasuredValue3 : '';
                        if ($scope._selectedActivityData.MeasuredValue || $scope._selectedActivityData.MeasuredValue2 || $scope._selectedActivityData.MeasuredValue3) {
                            $scope._isUpdateBtn = true;
                            $scope._isSaveBtn = false;
                        } else {
                            $scope._isUpdateBtn = false;
                            $scope._isSaveBtn = true;
                        }
                    }

                    groupCurrentLog();
                    if ($scope.scoreSetting && $scope.scoreSetting.ScoreColorList.length) {
                        var itemEvaluation = null;

                        if ($scope._selectedActivityData.EvaluationPoint === null || $scope._selectedActivityData.EvaluationPoint === 'null') {
                            itemEvaluation = global.getMatchedPropertyByProperty($scope.scoreSetting.ScoreColorList, "EvaluationPoint", null, null);
                        } else {
                            itemEvaluation = global.getMatchedPropertyByProperty($scope.scoreSetting.ScoreColorList, "EvaluationPoint", $scope._selectedActivityData.EvaluationPoint, null);
                        }

                        // if ($scope._selectedActivityData.EvaluationPoint == -1) {
                        $scope._selectedActivityData.EvaluationPoint = itemEvaluation.DisplayText;
                        $scope._selectedActivityData.Color = itemEvaluation.EvaluationColor;
                        // }

                        $timeout(function () {
                            if (itemEvaluation && itemEvaluation.EvaluationColor) {
                                $('#setDynamicBgColorId').css({ 'background-color': itemEvaluation.EvaluationColor });
                            }
                        }, 300);
                    }
                    setTimeout(function () {
                        if (!($scope._selectedActivityData.MeasurementType || $scope._selectedActivityData.MeasurementType2 || $scope._selectedActivityData.MeasurementType3)) {
                            $('.triggerPanel#descriptionId').addClass('active');
                            $('#descriptionId').trigger('click');
                        } else {
                            $('#activityId').trigger('click');
                        }
                    }, 500);
                    initSlider.callSlider('#activityDetail');
                });
            }

            var _isOverwrite = false;

            $scope._logActivityDataRecallCancel = function () {
                _isOverwrite = false;
                $('#confirmAlertModal').modal('hide');
            };

            $scope._logActivityDataRecallOk = function () {
                _isOverwrite = true;
                $scope._logActivityData();
                $('#confirmAlertModal').modal('hide');
            };

            $scope._logActivityData = function () {
                if (!$scope._currentPlayerData.TryOutId || $scope._currentPlayerData.TryOutId === '0') {
                    return;
                }
                var model = {};

                //var _measureValue = '', _measureValue2 = '', _measureValue3 = '';

                //if ($scope._selectedActivityData.MeasurementUnit == 'Yes/No') {
                //    if ($scope.yesNo.isYesNoMeasuredValue) {
                //        _measureValue = 1;
                //    } else {
                //        _measureValue = 0;
                //    }
                //} else {
                //    _measureValue = $scope._selectedActivityData.MeasuredValue;
                //}

                //if ($scope._selectedActivityData.MeasurementUnit2 == 'Yes/No') {
                //    if ($scope.yesNo.isYesNoMeasuredValue2) {
                //        _measureValue2 = 1;
                //    } else {
                //        _measureValue2 = 0;
                //    }
                //} else {
                //    _measureValue2 = $scope._selectedActivityData.MeasuredValue2;
                //}

                //if ($scope._selectedActivityData.MeasurementUnit3 == 'Yes/No') {
                //    if ($scope.yesNo.isYesNoMeasuredValue3) {
                //        _measureValue3 = 1;
                //    } else {
                //        _measureValue3 = 0;
                //    }
                //} else {
                //    _measureValue3 = $scope._selectedActivityData.MeasuredValue3;
                //}


                if ($scope._selectedActivityData.UseSet) {
                    model.TryoutId = $scope._currentPlayerData.TryOutId;
                    model.PBTemplateActivityId = $scope._selectedActivityData.ActivityId;
                    //model.MeasuredValue = $scope._selectedActivityData.MeasuredValue;
                    //model.MeasuredValue2 = $scope._selectedActivityData.MeasuredValue2;
                    //model.MeasuredValue3 = $scope._selectedActivityData.MeasuredValue3;

					model.MeasuredValue = $scope._selectedActivityData.MeasuredValue;
					model.MeasuredValue2 = $scope._selectedActivityData.MeasuredValue2;
					model.MeasuredValue3 = $scope._selectedActivityData.MeasuredValue3;

                    model.Reps = $scope._selectedActivityData.Reps || 1;
                    model.Strikes = 0;
                    model.Balls = 0;
                    model.AccuracyValue = 0;
                    model.HasAccuracy = false;
                    model.Duration = 0;
                    model.SetOrder = ($scope._currentSelectedActivity.AllowMultiRepsMeasurement == true) ? $scope.setModel.CurrentSetVal : 1;
                    model.Overwrite = _isOverwrite;
                }
                else {
                    model.TryoutId = $scope._currentPlayerData.TryOutId;
                    model.PBTemplateActivityId = $scope._selectedActivityData.ActivityId;

					model.MeasuredValue = $scope._selectedActivityData.MeasuredValue;
					model.MeasuredValue2 = $scope._selectedActivityData.MeasuredValue2;
					model.MeasuredValue3 = $scope._selectedActivityData.MeasuredValue3;

                    model.Reps = $scope._selectedActivityData.Reps || 1;
                    model.Strikes = 0;
                    model.Balls = 0;
                    model.AccuracyValue = 0;
                    model.HasAccuracy = false;
                    model.Duration = 0;
                }
                API.post('/ProgramBuilder/PlayerActivityMeasurementLog', JSON.stringify(model), {
                    ShowLoader: true,
                    HideSuccessMsgForMsgCodes: ["DUP"]
                }).then(function (data) {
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
                        //        //getCurrentSelectedActivityData();
                        //        _isOverwrite = false;
                        //        //if ($scope._selectedActivityData.UseSet) {
                        //        //    $timeout(function () {
                        //        //        $scope._selectedActivityData.MeasuredValue = '';
                        //        //        $scope._selectedActivityData.MeasuredValue2 = '';
                        //        //        $scope._selectedActivityData.MeasuredValue3 = '';
                        //        //        $scope._selectedActivityData.Reps = '';
                        //        //    }, 100);
                        //        //}
                        //    }
                        //}, {
                        //        "buttons": {
                        //            "done": "Yes",
                        //            "cancel": "No",
                        //            "isDelete": false
                        //        }
                        //    });
                        //    <div Id="saveBtnAppend"></div>
                        //   <span class="btn-cancel" data-dismiss="modal" id="btn-cancelId">Cancel</span>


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
                        getCurrentSelectedActivityData();
                        //if ($scope._selectedActivityData.UseSet) {
                        //    $scope._selectedActivityData.MeasuredValue = '';
                        //    $scope._selectedActivityData.MeasuredValue2 = '';
                        //    $scope._selectedActivityData.MeasuredValue3 = '';
                        //    $scope._selectedActivityData.Reps = '';
                        //}
                    }
                    //if ($scope._selectedActivityData.MeasurementType || $scope._selectedActivityData.MeasurementType2 || $scope._selectedActivityData.MeasurementType3) {
                    if (!$scope._selectedActivityData.IsComplete && !$scope._selectedActivityData.IsSkipped) {
                        if ($scope._isUpdateBtn || $scope._isSaveBtn) {
                            $timeout(function () {
                                initSlider.closeSlider();
                            }, 1000);
                        }
                    }
                    //}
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
            }
            $scope.getSelectedPlayerDetail = function (playerData) {
                getOverallAverageEvalScore(playerData.TryOutId);
                
                if ($scope.tryoutPlayerList.length > 0) {
                    if (playerData.UserId) {
                        $scope._currentPlayerData = global.getMatchedPropertyByProperty($scope.tryoutPlayerList, 'UserId', playerData.UserId, null);
                        getCurrentSelectedActivityData();

                        getPbTemplateCoachSummary($scope._currentPlayerData.TryOutId);

                        $('.player-list-slider-wrapper').removeClass('open');
                    }
                }
            }
            $scope.nextPlayer = function () {
                $scope._currentPlayerIndex++;
                var playerListLength = $scope.tryoutPlayerList.length;

                if (playerListLength == 1)
                    return;
                if ($scope._currentPlayerIndex > (playerListLength - 1)) {
                    $scope._currentPlayerIndex = 0;
                    $scope._currentPlayerData = $scope.tryoutPlayerList[$scope._currentPlayerIndex];
                    getCurrentSelectedActivityData();
                } else {
                    $scope._currentPlayerData = $scope.tryoutPlayerList[$scope._currentPlayerIndex];
                    getCurrentSelectedActivityData();
                }

            };

            $scope.prevPlayer = function () {
                $scope._currentPlayerIndex--;
                var playerListLength = $scope.tryoutPlayerList.length;
                if (playerListLength == 1)
                    return;
                if ($scope._currentPlayerIndex < 0) {
                    $scope._currentPlayerIndex = (playerListLength - 1);
                    $scope._currentPlayerData = $scope.tryoutPlayerList[$scope._currentPlayerIndex];
                    getCurrentSelectedActivityData();
                } else {
                    $scope._currentPlayerData = $scope.tryoutPlayerList[$scope._currentPlayerIndex];
                    getCurrentSelectedActivityData();
                }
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
            $scope._previewActivity($scope._selectedActivityData.ActivityId);


            $scope.activityMeasurementDeleteOk = function (pbTemplateActivityId, activitySetId) {

                API.delete('/Scheduler/PlayerActivityMeasurementDelete/' + $scope._currentPlayerData.TryOutId + '/' + pbTemplateActivityId + '/' + activitySetId, { ShowLoader: true }).then(function (data) {
                    getCurrentSelectedActivityData();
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

                //confirm('Are you sure want to delete?', function (done) {
                //    if (done) {
                //        API.delete('/Scheduler/PlayerActivityMeasurementDelete/' + $scope._currentPlayerData.TryOutId + '/' + pbTemplateActivityId + '/' + activitySetId, { ShowLoader: true }).then(function (data) {
                //            getCurrentSelectedActivityData();
                //        })
                //    }
                //}, {
                //        "buttons": {
                //            "done": "Delete",
                //            "cancel": "Cancel",
                //            "isDelete": true
                //        }
                //    });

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

                API.delete('/Scheduler/PlayerActivityMeasurementDeleteUseSetFalseCase/' + $scope._currentPlayerData.TryOutId + '/' + pbTemplateActivityId, { ShowLoader: true }).then(function (data) {
                    getCurrentSelectedActivityData();
                })
                $('#confirmAlertModal').modal('hide');
            };

            $scope.activityMeasurementDeleteUseSetFalseCase = function () {
                var pbTemplateActivityId = $scope._selectedActivityData.ActivityId;


                //confirm('Are you sure want to delete?', function (done) {
                //    if (done) {
                //        API.delete('/Scheduler/PlayerActivityMeasurementDeleteUseSetFalseCase/' + $scope._currentPlayerData.TryOutId + '/' + pbTemplateActivityId, { ShowLoader: true }).then(function (data) {
                //            getCurrentSelectedActivityData();
                //        })
                //    }
                //}, {
                //        //"title": "Demo Confirm",
                //        "buttons": {
                //            "done": "Delete",
                //            "cancel": "Cancel",
                //            "isDelete": true
                //        }
                // });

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

            $scope._setAsIncompleteCurrentActivity = function () {
                var activityId = $scope._selectedActivityData.ActivityId;
                API.post('/Scheduler/PlayerActivitySetAsComplete/' + $scope._currentPlayerData.TryOutId + '/' + activityId + '/' + false, { ShowLoader: true }).then(function (data) {
                    getCurrentSelectedActivityData();
                });
            };

            $scope._setAsCompleteCurrentActivity = function () {
                var activityId = $scope._selectedActivityData.ActivityId;
                API.post('/Scheduler/PlayerActivitySetAsComplete/' + $scope._currentPlayerData.TryOutId + '/' + activityId + '/' + true, { ShowLoader: true }).then(function (data) {
                    getCurrentSelectedActivityData();

                    $timeout(function () {
                        initSlider.closeSlider();
                    }, 1000);

                });
            };

            $scope._undoSkippedCurrentActivity = function () {
                var activityId = $scope._selectedActivityData.ActivityId;
                API.post('/Scheduler/SetActivitySkip/' + $scope._currentPlayerData.TryOutId + '/' + activityId + '/' + false, { ShowLoader: true }).then(function (data) {
                    getCurrentSelectedActivityData();

                });
            };
            $scope._viewAttendeeListSlider = function () {
                initSlider.callSlider('#activityAttendee');
            }

            $scope._skipCurrentActivity = function () {
                var activityId = $scope._selectedActivityData.ActivityId;
                API.post('/Scheduler/SetActivitySkip/' + $scope._currentPlayerData.TryOutId + '/' + activityId + '/' + true, { ShowLoader: true }).then(function (data) {
                    getCurrentSelectedActivityData();

                    $timeout(function () {
                        initSlider.closeSlider();
                    }, 1000);
                });
            };

            var getColorCodes = function () {
                if (_orgId && _orgId != '0') {
                    API.get('/OrgSettings/GetOrgEvaluationScoreSettings/' + _orgId).then(function (data) {
                        var colorList = [{ EvaluationColor: '#000', EvaluationPoint: null, DisplayText: 'N/A' }];
                        angular.forEach(data['ScoreColorList'], function (obj, key) {
                            colorList.push({ EvaluationColor: obj.EvaluationColor, EvaluationPoint: obj.EvaluationPoint, DisplayText: obj.EvaluationPoint });
                        });
                        data['ScoreColorList'] = colorList;
                        $scope.scoreSetting = data;
                    });
                }
            }; getColorCodes();

            $scope._tryoutDetail = {};
            //var getPlayerDetail = function (userId) {
            //    var executeUrl = '/Scheduler/GetPlayerExecuteInfo/' + eventMetaId + '/' + userId;
            //    API.get(executeUrl, { ShowLoader: true }).then(function (data) {
            //        $scope._tryoutDetail = {};
            //        $scope._tryoutDetail = data['Data'];
            //    });
            //};

            var loadVideo = function (videos) {

                console.log(videos[0].FileUrl);

                $("#videoPreview").html("");
                if (videos[0].IsUrl) {
                    if (videos[0].FileUrl.indexOf('http') == -1) {

                        console.log('already http n');
                       // console.log(JSON.stringify(obj));

                        try {
                             // PPN.openLinkInDefBrowser('https://' + videos[0].FileUrl);
                            var sendToObj = {
                                FunctionName: "openLinkInDefBrowser",
                                EventMetaId: "",
                                EventTitle: "",
                                SurveyId: "",
                                Url: 'http://' + videos[0].FileUrl,
                               // Url: videos[0].FileUrl,
                                IsFromPushNotification: window.isFromPushNotification || ""
                            };
                            PPN.exitWebView(JSON.stringify(sendToObj));
                        }
                        catch (e) {
                        }
                    } else {
                         //  PPN.openLinkInDefBrowser(videos[0].FileUrl);
                        var obj = {
                            FunctionName: "openLinkInDefBrowser",
                            EventMetaId: "",
                            EventTitle: "",
                            SurveyId: "",
                            Url: videos[0].FileUrl,
                            IsFromPushNotification: window.isFromPushNotification || ""
                        };
                        console.log('already http y');
                        console.log(JSON.stringify(obj));

                        PPN.exitWebView(JSON.stringify(obj));
                    }
                }
                if (videos !== null && videos.length > 0 && videos[0].IsUrl == false) {
                    if (videos[0].FilePathUrl) {
                        $scope.videoUrlPath = videos[0].FilePathUrl;
                        //  $scope.videoUrlPath = "http://devapi.ppnsports.com/api/Library/PlayVideo/3d5c8678-bcfa-4ec4-a849-10e5fa5413b3?access_token=5hrBR4mBVsfQIUeZDiPbVD-dX5YcNauGt-gCMBWrJ7j4y82Fiqi89vYe0MsMGgDo2HsKPnbDgO-gPlgwRRyItSmB2dAdLhNgtRg0HIlzqA7buIJPEf8BWNY5_stcOus_okL1UWbOkAPySFFA8XisZEiPx66QcUG3I9kE0HcG4Cyu8e8Q2hRthnqW-jMiAaGVLTII_gLfRxSW3IwJDvUkWiccsr1_kN3IgLHm3eIumGxAut49L-effR_NHjqPPhEwkOZbK1WdOlzO1AUAF2Oa1vyRrQ8v9UKNppl8dj0tmaSsuXfjC4RfMnBkR8bEkoxuFkgJYTUgjq1S2IoFzjtaCynU12xvfo8dC2p_bDT3I8MT89UUvv_69r_T6w_6UYzDUqr4UHLPOX3AM3ri2ZwNYOq0rKZeCfmJalktvYgN7KQ&amp;t=439";
                        var htmlVideo = "<video width='100%' controls> <source src='" + $scope.videoUrlPath + "' type='video/mp4'></video>";
                        $timeout(function () {
                            $("#videoPreview").append(htmlVideo);
                            initSlider.callSlider('#activityVideo');
                        }, 500);
                    }
                }
            };
            $scope.showVideo = function (VideoPath) {
                loadVideo(VideoPath);
            };

            var loadImage = function (images) {
                $scope.imgs = [];
                for (var i = 0; i < images.length; i++) {
                    $scope.imgs.push(images[i].FilePathUrl);
                    //        if ($scope.imgs.length > 0) {
                    //$http.get(apiURL + "/activitybuilder/getimage/" + images[i].ActivityFileId, { ShowLoader: true }).then(function (response) {
                    //    if (response.status == 200) {
                    //        $scope.imgs.push({ href: "data:image/jpg;base64," + response.data.Data });
                    //        if ($scope.imgs.length > 0) {
                    //            $scope._currentActivityImg = "";
                    //            $scope._currentActivityImg = $scope.imgs[0].href;
                    //        }
                    //    }
                    //});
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

            $scope.showImage = function (images) {
                $scope._currentActivityImg = "";
                loadImage(images);
                initSlider.callSlider('#activityImage');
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
                            $scope._selectedActivityData[Type] = prevVal;
                        }
                    }
                }

            };


            $scope.downloadInstructionFile = function (instructionPath) {
                PPN.downloadResource(instructionPath[0].FilePathUrl, instructionPath[0].FileName);
            };

            $scope.getSelectedItem = function (item) {

                var preEvaluationPoint = $scope._selectedActivityData.EvaluationPoint;
                var prevEvaluationColor = $scope._selectedActivityData.Color;

                $scope._selectedActivityData.EvaluationPoint = item.EvaluationPoint;
                $timeout(function () {
                    $('#setDynamicBgColorId').css({ 'background-color': item.EvaluationColor });
                    $('.p-d-options').css({ 'height': '0px', 'padding': '0px', 'top': '0px', 'box-shadow': 'none', 'border': 'none', 'opacity': 0 });
                }, 300);
                var model = {};
                model.TryoutId = $scope._currentPlayerData.TryOutId;
                model.PBTemplateActivityId = $scope._selectedActivityData.ActivityId;
                model.EvaluationPoint = $scope._selectedActivityData.EvaluationPoint;//TryParseInt($scope._selectedActivityData.EvaluationPoint,null);
                API.post('/ProgramBuilder/PlayerActivityMeasurementEvaluation', JSON.stringify(model), { ShowLoader: true }).then(function (data) {
                    getOverallAverageEvalScore($scope._currentPlayerData.TryOutId);
                }, function (res) {
                    if ($scope._selectedActivityData.EvaluationPoint == null || $scope._selectedActivityData.EvaluationPoint == 'null') {
                        $scope._selectedActivityData.EvaluationPoint = preEvaluationPoint;
                        $timeout(function () {
                            $('#setDynamicBgColorId').css({ 'background-color': prevEvaluationColor });
                        }, 300);
                        return;
                    }

                    if ($scope._selectedActivityData.EvaluationPoint) {
                        $scope._selectedActivityData.EvaluationPoint = preEvaluationPoint;
                        $timeout(function () {
                            $('#setDynamicBgColorId').css({ 'background-color': prevEvaluationColor });
                        }, 300);

                    } else {
                        $scope._selectedActivityData.EvaluationPoint = $scope.scoreSetting.ScoreColorList[0].EvaluationPoint;
                        $timeout(function () {
                            $('#setDynamicBgColorId').css({ 'background-color': $scope.scoreSetting.ScoreColorList[0].EvaluationColor });
                        }, 300);
                    }

                    });
            };


            function dmyOrdA(a, b) { return myDate(a) - myDate(b); };
            function dmyOrdD(a, b) { return myDate(b) - myDate(a); };
            function myDate(s) { var a = s.split(/-|\//); return new Date(a[2], a[1] - 1, a[0]); };

            $scope._currentLogDates = [];
            var groupCurrentLog = function () {
                $scope._currentLogDates = [];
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
            }


            $scope.getPastLog = function () {
                var d = new Date();
                //d.setDate(d.getDate() - 1);

                var lastDay = new Date(parseInt(d.getFullYear()), parseInt(d.getMonth()) + 1, 0);

                $scope.getActivityLogDataBeetWeenDate = function () {
                    var getModel = {};
                    getModel.FromDate = $scope._startDate;
                    getModel.ToDate = moment(lastDay.toString()).format('MM/DD/YYYY'), //moment(d.toString()).format('MM/DD/YYYY');
                        getModel.UserId = $scope._currentPlayerData.UserId;
                    getModel.PBActivityIds = $scope._currentSelectedActivity.ActivityId.toString();
                    getModel.OrganizationId = _orgId;
                    $scope._playerActivityLogData = [];
                    API.getWithParams('/report/PlayerActivityLogReport', getModel).then(function (data) {
                        var data = data.Data;
                        if (data && data.length) {
                            $scope._playerActivityLogData = data; // addWeekAndDayNumber(data);
                            $scope._pastLogList = [];

                            angular.copy($scope._playerActivityLogData, $scope._pastLogList);

                            // remove latest log
                            // if ($scope._selectedActivityData && $scope._selectedActivityData.ActivitySets.length) {
                            // var currentActivitySetId = $scope._selectedActivityData.ActivitySets[$scope._selectedActivityData.ActivitySets.length - 1].ActivitySetId;
                            // var index = global.functiontofindIndexByKeyValue($scope._pastLogList, "PlayerActivitySetId", currentActivitySetId);
                            // if (index != null) {
                            // $scope._pastLogList.splice(index, 1);
                            // }
                            // }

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

            $scope.callAccordion = function (id) {
                $(id).find('.survey-info-section-down-up >span.svg-img').toggleClass('svg-down-arrow-w-img svg-up-arrow-w-img');
                $(id).parents('.activity-section-accr').find('.activity-section-accr-body').stop().slideToggle(400);
            }

            $scope.goToEventDetailPage = function () {
                $location.path('/eventdetail/' + $routeParams.eventMetaId);
                //getPbTemplateCoachSummary(tryoutID);
            };

            //PbTemplate coach summary
            var initPbTemplateSummary = function () {
                $scope.pbTemplateStrength = "";
                $scope.pbTemplateWeakness = "";
                $scope.pbTemplateActionPlan = "";
                $scope.pbTemplateCoachNotes = "";
            }
            initPbTemplateSummary();

            var getPbTemplateCoachSummary = function (tryoutId) {
                API.get("/ProgramBuilder/GetPbTemplateCoachSummary/" + tryoutId).then(function (data) {
                    initPbTemplateSummary();
                    if (data.Data) {
                        $scope.pbTemplateStrength = data.Data.Strength;
                        $scope.pbTemplateWeakness = data.Data.Weakness;
                        $scope.pbTemplateActionPlan = data.Data.ActionPlan;
                        $scope.pbTemplateCoachNotes = data.Data.CoachNotes;
                    }
                });
            }

            $scope.savePbTemplateCoachSummary = function () {
                var model = {
                    TryoutId: $scope._currentPlayerData.TryOutId,
                    //Summary: $scope.pbTemplateSummary,
                    //ActionPlan: $scope.pbTemplateActionPlan
                    Strength: $scope.pbTemplateStrength,
                    Weakness: $scope.pbTemplateWeakness,
                    ActionPlan: $scope.pbTemplateActionPlan,
                    CoachNotes: $scope.pbTemplateCoachNotes
                };
                API.post("/ProgramBuilder/PbTemplateCoachSummaryUpdate", model).then(function (data) {

                });
            }

            //Coach Note
            $scope.saveActivityNote = function (note) {
                if (!$scope._currentPlayerData.TryOutId || $scope._currentPlayerData.TryOutId === '0') {
                    return;
                }

                var model = {
                    TryoutId: $scope._currentPlayerData.TryOutId,
                    Note: note
                };
                API.post('/ProgramBuilder/PlayerActivityGroupNoteUpdate', JSON.stringify(model)).then(function (res) {

                });
            }
        }]);

})(angular.module('MobileViewModule'));

