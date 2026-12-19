(function (module) {

    module.controller('MvProgramExecuteCoachCtrl', ['$scope', '$http', '$routeParams', '$location', 'API', '$rootScope', '$timeout', 'groupEventDataService',
        '$filter', 'sharedEventDataService',
    function ($scope, $http, $routeParams, $location, API, $rootScope, $timeout, groupEventDataService, $filter, sharedEventDataService) {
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
        if ($scope.userType == 'player' || $scope.userType == 'Player') {
            $scope.isPlayer = true;
        }
        $scope._logDates = [];

        $scope._setHeaderProgramType = '';
        $scope._setHeaderActivityType = '';
        $scope._allActivitySets = [];
        var _orgId = 0;
        var eventMetaId = 0;
        var tryoutId = 0;
        eventMetaId = $routeParams.eventMetaId;
        var _pbTemplateId = $routeParams.pbTemplateId;

        $scope._evtData = sharedEventDataService.getData();
        $scope._setHeaderProgramType = $scope._evtData.ProgramTypeCode;

        $scope._currentActivityImg = "";
        $scope._selectedActivityId = 0;
        $scope._selectedActivity = {};
        $scope._tryoutDetail = {};
        $scope._activityDetail = { TotalScore: 0, AverageScore: 0 };
        $scope.scoreSetting = {};
        $scope.currentActivityGroupId = 0;
        $scope.currentActivityGroupIndex = 0;
        var _userId = 0;
        var pbTemplateDetail = {};
        $scope.currentActivityId = 0;
        $scope.imgs = [];
        if (window.GlbOrganizationId && window.GlbOrganizationId !== '0') {
            _orgId = window.GlbOrganizationId;
        } else {
            //for browser ..
            if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                _orgId = localStorage['_OrgId'];
            }
        }

        $scope._isUpdateBtn = false;
        $scope._isSaveBtn = true;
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
            //$('.activity-section-accr-header').on('click', function () {
            //    $(this).find('i.fa').toggleClass('fa-chevron-down fa-chevron-up');
            //    $(this).parents('.activity-section-accr').find('.activity-section-accr-body').stop().slideToggle(400);
            //});
        };

        var activityMeasurementSliderInit = function () {
            $('#foo3').carouFredSel({
                auto: false,
                responsive: true,
                width: '100%',
                scroll: 1,
                items: {
                    width: 400,
                    //	height: '30%',	//	optionally resize item-height
                    height: 50,
                    visible: {
                        min: 1,
                        max: 1
                    }
                },
                prev: '#prev3',
                next: '#next3',
                pagination: "#pager3",
                mousewheel: false,
                swipe: {
                    onMouse: false,
                    onTouch: false
                }
            });
        };

        var getEvaluationColor = function () {
            var tempAvgScore = $scope._activityDetail.AverageScore;
            if (tempAvgScore.toString().indexOf('.') !== -1) {
                tempAvgScore = parseInt(tempAvgScore.toString().substring(0, tempAvgScore.toString().indexOf('.')));
            }
            $scope._activityDetail['EvaluationColor'] = global.getMatchedPropertyByProperty($scope.scoreSetting['ScoreColorList'], 'EvaluationPoint', tempAvgScore, 'EvaluationColor');
        }
        var getActivityDetailByTab = function (actGroupId) {
            $scope._activityDetail = {};
            if (pbTemplateDetail && pbTemplateDetail.ActivitiesJson.length) {
                $scope._activityDetail = global.getMatchedPropertyByProperty(pbTemplateDetail.ActivitiesJson, "ActivityGroupId", actGroupId, null);
            }
        };
        $scope.itemOfEvalGroupActivities = function (item) {
            $scope.currentActivityId = item.ActivityId; // item.ActivityId => ActivityMasterId
            getPbtActivityData(item.ActivityId);
            //$timeout(function () {
            //    $('.triggerPanel').parents('.ppn-mv-tab-panel-wrapper').find('.triggerPanel').removeClass('active');
            //    $('#activityId').addClass('active');
            //    var targetPanel = $('.triggerPanel').attr('targetPanel');
            //    $('.triggerPanel').parents('.ppn-mv-tab-panel-wrapper').find('.ppn-mv-panel').css({ 'display': 'none' });
            //    $('#activityId').parents('.ppn-mv-tab-panel-wrapper').find(targetPanel).css({ 'display': 'block' });
            //}, 500);
            $scope.initPlayer();
        };

        $scope.curretPlayerData = {};
        $scope._userIndex = 0;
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
                    for (var i = 0; i < $scope.tryoutPlayerList.length; i++) {
                        $scope.tryoutPlayerList[i].Alphabet = $scope.tryoutPlayerList[i].FullName.charAt(0);
                    }
                    if ($scope.tryoutPlayerList.length > 0) {
                        $scope._userIndex = 0;
                        _userId = $scope.tryoutPlayerList[0].UserId;
                        //angular.copy($scope.tryoutPlayerList[0], $scope.curretPlayerData);
                        getPlayerDetail(true);
                    }
                }
            });
        };

        var getPbtActivityData = function (activityMasterId) {

            $scope.currentActivityId = activityMasterId;
            API.get("/Scheduler/GetPlayerEvaluationByActivityId/" + tryoutId + '/' + activityMasterId, { ShowLoader: true }).then(function (data) {

                var data = data.Data;
                $scope._setHeaderActivityType = data.ActivityTypeName;
                $scope._selectedActivity = {};
                angular.copy(data, $scope._selectedActivity);
                $scope._selectedActivityId = data.ActivityId;
                $scope._selectedActivityData = {};
                angular.copy(data, $scope._selectedActivityData);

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
                $timeout(function () {
                    activityMeasurementSliderInit();
                }, 200);

                if ($scope.scoreSetting && $scope.scoreSetting.ScoreColorList.length) {
                    var itemEvaluation = global.getMatchedPropertyByProperty($scope.scoreSetting.ScoreColorList, "EvaluationPoint", $scope._selectedActivityData.EvaluationPoint, null);
                    if (!$scope._selectedActivityData.EvaluationPoint) {
                        $scope._selectedActivityData.EvaluationPoint = itemEvaluation.DisplayText;
                    }
                    $timeout(function () {
                        $('#setDynamicBgColorId').css({ 'background-color': itemEvaluation.EvaluationColor });
                    }, 300);
                }
                initSlider.callSlider('#activityDetail');
                setTimeout(function () {
                    if (!($scope._selectedActivity.MeasurementType || $scope._selectedActivity.MeasurementType2 || $scope._selectedActivity.MeasurementType3)) {
                        $('.triggerPanel#descriptionId').addClass('active');
                        $('#descriptionId').trigger('click');
                        //_previewActivity(_selectedActivity.ActivityId);
                    } else {
                        $('#activityId').trigger('click');
                    }
                }, 500);

                //$timeout(function () {
                //    $('.triggerPanel').parents('.ppn-mv-tab-panel-wrapper').find('.triggerPanel').removeClass('active');
                //    $('#activityId').addClass('active');
                //    var targetPanel = $('.triggerPanel').attr('targetPanel');
                //    $('.triggerPanel').parents('.ppn-mv-tab-panel-wrapper').find('.ppn-mv-panel').css({ 'display': 'none' });
                //    $('#activityId').parents('.ppn-mv-tab-panel-wrapper').find(targetPanel).css({ 'display': 'block' });
                //}, 500);
            });
        }

        var getPbTemplateDetail = function () {
            API.get("/programbuilder/GetDetails/" + _pbTemplateId, { ShowLoader: true }).then(function (data) {
                pbTemplateDetail = data.Data;
            });
        }
        getPbTemplateDetail();


        var getPlayerDetail = function (isInit) {
            var executeUrl = '/Scheduler/GetPlayerExecuteInfo/' + eventMetaId + '/' + _userId;
            API.get(executeUrl, { ShowLoader: true }).then(function (data) {
                $scope._tryoutDetail = {};
                tryoutId = data['Data'].TryOutId;
                $scope._tryoutDetail = data['Data'];
                if ($scope._tryoutDetail.ActivityGroup && $scope._tryoutDetail.ActivityGroup.length) {
                    $scope.switchActivityGroupTab($scope._tryoutDetail.ActivityGroup[0].Id);
                    $scope.currentActivityGroupId = $scope._tryoutDetail.ActivityGroup[0].Id;
                    $scope.currentActivityGroupIndex = 0;
                }
                if (isInit === false) {
                    getPbtActivityData($scope.currentActivityId);
                }
            });
        };
        $scope.nextActivityGroup = function (currentIndex) {
            try {
                $rootScope.layout.loading = true;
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
                $timeout(function () {
                    $('.activity-section-accr-body').css({ 'display': 'block' });
                    $('.activity-section-accr-body').css({ 'display': 'block' });
                    $('.activity-section-accr-header').find('i.fa').removeClass('fa-chevron-up').addClass('fa-chevron-down ');
                    $rootScope.layout.loading = false;
                }, 3000);
            } catch (e) {
                $rootScope.layout.loading = false;
            }
        };
        $scope.prevActivityGroup = function (currentIndex) {
            try {
                $rootScope.layout.loading = true;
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
                $timeout(function () {
                    $('.activity-section-accr-body').css({ 'display': 'block' });
                    $('.activity-section-accr-body').css({ 'display': 'block' });
                    $('.activity-section-accr-header').find('i.fa').removeClass('fa-chevron-up').addClass('fa-chevron-down ');
                    $rootScope.layout.loading = false;
                }, 2800);

            } catch (e) {
                $rootScope.layout.loading = false;
            }
        };
        $scope.prevPlayer = function (idx) {
            if ($scope.tryoutPlayerList.length > 1) {
                if (idx === 0) {
                    _userId = $scope.tryoutPlayerList[$scope.tryoutPlayerList.length - 1].UserId;
                    $scope._userIndex = $scope.tryoutPlayerList.length - 1;
                }
                else {
                    _userId = $scope.tryoutPlayerList[idx - 1].UserId;
                    $scope._userIndex = idx - 1;
                }
                getPlayerDetail(false);
            }
        }
        $scope.nextPlayer = function (idx) {
            if ($scope.tryoutPlayerList.length > 1) {
                if ($scope.tryoutPlayerList.length === (idx + 1)) {
                    _userId = $scope.tryoutPlayerList[0].UserId;
                    $scope._userIndex = 0;
                    angular.copy($scope.tryoutPlayerList[$scope._userIndex], $scope.curretPlayerData);
                }
                else {
                    _userId = $scope.tryoutPlayerList[idx + 1].UserId;
                    $scope._userIndex = idx + 1;
                    angular.copy($scope.tryoutPlayerList[$scope._userIndex], $scope.curretPlayerData);
                }
                getPlayerDetail(false);
            }
        }

        $scope.initPlayer = function (idx) {
            idx = $scope._userIndex;
            if ($scope.tryoutPlayerList.length > 1) {
                if (idx === 0) {
                    _userId = $scope.tryoutPlayerList[0].UserId;
                    $scope._userIndex = 0;
                }
                getPlayerDetail(false);
            }
        };

        $scope.switchActivityGroupTab = function (tabId) {
            var currentTabId = parseInt(tabId);
            getActivityDetailByTab(currentTabId);
            $timeout(function () {
                mobileExecuteAccordionInit();
            }, 1000);
        };

        var getColorCodes = function () {
            if (_orgId && _orgId != '0') {
                API.get('/OrgSettings/GetOrgEvaluationScoreSettings/' + _orgId).then(function (data) {
                    var colorList = [{ EvaluationColor: '#000', EvaluationPoint: 0, DisplayText: 'N/A' }];
                    angular.forEach(data['ScoreColorList'], function (obj, key) {
                        colorList.push({ EvaluationColor: obj.EvaluationColor, EvaluationPoint: obj.EvaluationPoint, DisplayText: obj.EvaluationPoint });
                    });
                    data['ScoreColorList'] = colorList;
                    $scope.scoreSetting = data;
                });
            }
            else {
                //API.get('/OrgSettings/GetPlayerEvaluationScoreSettings/' + eventMetaId).then(function (data) {
                //    var colorList = [{ EvaluationColor: '#000', EvaluationPoint: 0, DisplayText: 'N/A' }];
                //    angular.forEach(data['ScoreColorList'], function (obj, key) {
                //        colorList.push({ EvaluationColor: obj.EvaluationColor, EvaluationPoint: obj.EvaluationPoint, DisplayText: obj.EvaluationPoint });
                //    });
                //    data['ScoreColorList'] = colorList;
                //    $scope.scoreSetting = data;
                //});
            }
        };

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

        function fn_DateCompare(DateA, DateB) {
            var a = new Date(DateA);
            var b = new Date(DateB);
            var msDateA = Date.UTC(a.getFullYear(), a.getMonth() + 1, a.getDate());
            var msDateB = Date.UTC(b.getFullYear(), b.getMonth() + 1, b.getDate());

            if (parseFloat(msDateA) < parseFloat(msDateB))
                return -1;  // lt
            else if (parseFloat(msDateA) == parseFloat(msDateB))
                return 0;  // eq
            else if (parseFloat(msDateA) > parseFloat(msDateB))
                return 1;  // gt
            else
                return null;  // error
        }

        function dmyOrdA(a, b) { return myDate(a) - myDate(b); };
        function dmyOrdD(a, b) { return myDate(b) - myDate(a); };
        function myDate(s) { var a = s.split(/-|\//); return new Date(a[2], a[1] - 1, a[0]); };

        $scope.getPastLog = function () {
            $scope.getActivityLogDataBeetWeenDate = function () {
                var getModel = {};
                getModel.FromDate = $scope._startDate;
                getModel.ToDate = $scope._endDate;
                getModel.UserId = _userId;
                getModel.PBActivityIds = $scope.currentActivityId.toString();
                $scope._playerActivityLogData = [];
                API.getWithParams('/report/PlayerActivityLogReport', getModel).then(function (data) {
                    var data = data.Data;
                    if (data && data.length) {
                        $scope._playerActivityLogData = data; // addWeekAndDayNumber(data);
                        $scope._pastLogList = [];

                        angular.copy($scope._playerActivityLogData, $scope._pastLogList);

                        if ($scope._selectedActivityData && $scope._selectedActivityData.ActivitySets.length) {
                            var currentActivitySetId = $scope._selectedActivityData.ActivitySets[$scope._selectedActivityData.ActivitySets.length - 1].ActivitySetId;
                            var index = global.functiontofindIndexByKeyValue($scope._pastLogList, "PlayerActivitySetId", currentActivitySetId);

                            if (index != null)
                            {
                                $scope._pastLogList.splice(index, 1);
                            }
                        }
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
            //try {
            //    if ($scope._selectedActivityData.ActivitySets && $scope._selectedActivityData.ActivitySets.length > 0) {
            //        $scope._pastLogList = [];
            //        angular.copy($scope._selectedActivityData.ActivitySets, $scope._pastLogList);
            //        $scope._pastLogList.pop();

            //        $scope._logDates = [];
            //        for (var i = 0; i < $scope._pastLogList.length; i++) {
            //            if ($scope._logDates.indexOf($scope._pastLogList[i].LoggedDate) < 0) {
            //                $scope._logDates.push($scope._pastLogList[i].LoggedDate);
            //            }
            //        };
            //        $scope._logDates.sort(function (a, b) {
            //            return a < b;
            //        });
            //    }
            //} catch (e) {
            //}
        };

        $scope.getSelectedItem = function (item) {

            var preEvaluationPoint = $scope._selectedActivityData.EvaluationPoint;
            var prevEvaluationColor = $scope._selectedActivityData.Color;

            $scope._selectedActivityData.EvaluationPoint = item.DisplayText;
            $timeout(function () {
                $('#setDynamicBgColorId').css({ 'background-color': item.EvaluationColor });
                $('.p-d-options').css({ 'height': '0px', 'padding': '0px', 'top': '0px', 'box-shadow': 'none', 'border': 'none', 'opacity': 0 });
            }, 300);
            var model = {};
            model.TryoutId = tryoutId;
            model.PBTemplateActivityId = $scope._selectedActivity.ActivityId;
            model.EvaluationPoint = TryParseInt($scope._selectedActivityData.EvaluationPoint,null);
            API.post('/ProgramBuilder/PlayerActivityMeasurementEvaluation', JSON.stringify(model), { ShowLoader: true }).then(function (data) {

            }, function (res) {

                if ($scope._selectedActivityData.EvaluationPoint) {
                    $scope._selectedActivityData.EvaluationPoint = preEvaluationPoint;
                    $timeout(function () {
                        $('#setDynamicBgColorId').css({ 'background-color': prevEvaluationColor });
                    }, 300);

                } else {
                    $scope._selectedActivityData.EvaluationPoint = $scope.scoreSetting.ScoreColorList[0].DisplayText;
                    $timeout(function () {
                        $('#setDynamicBgColorId').css({ 'background-color': $scope.scoreSetting.ScoreColorList[0].EvaluationColor });
                    }, 300);
                }

            });
        };

        $scope._logActivityData = function () {
            if (!tryoutId || tryoutId === '0') {
                return;
            }
            var model = {};
            if ($scope._selectedActivity.UseSet) {
                model.TryoutId = tryoutId;
                model.PBTemplateActivityId = $scope._selectedActivity.ActivityId;
                model.MeasuredValue = $scope._selectedActivity.MeasuredValue || 0;
                model.MeasuredValue2 = $scope._selectedActivity.MeasuredValue2 || 0;
                model.MeasuredValue3 = $scope._selectedActivity.MeasuredValue3 || 0;
                model.Reps = $scope._selectedActivity.Reps || 1;
                model.Strikes = 0;
                model.Balls = 0;
                model.AccuracyValue = 0;
                model.HasAccuracy = false;
                model.Duration = 0;
            }
            else {
                model.TryoutId = tryoutId;
                model.PBTemplateActivityId = $scope._selectedActivity.ActivityId;
                model.MeasuredValue = $scope._selectedActivity.MeasuredValue || null;
                model.MeasuredValue2 = $scope._selectedActivity.MeasuredValue2 || null;
                model.MeasuredValue3 = $scope._selectedActivity.MeasuredValue3 || null;
                model.Reps = $scope._selectedActivity.Reps || 1;
                model.Strikes = 0;
                model.Balls = 0;
                model.AccuracyValue = 0;
                model.HasAccuracy = false;
                model.Duration = 0;
            }
            API.post('/ProgramBuilder/PlayerActivityMeasurementLog', JSON.stringify(model), { ShowLoader: true }).then(function (data) {
                getPbtActivityData($scope.currentActivityId);
                if ($scope._selectedActivity.UseSet) {
                    $scope._selectedActivity.MeasuredValue = '';
                    $scope._selectedActivity.MeasuredValue2 = '';
                    $scope._selectedActivity.MeasuredValue3 = '';
                    $scope._selectedActivity.Reps = '';
                }
            });
        }

        $scope._viewAttendeeListSlider = function () {
            initSlider.callSlider('#activityAttendee');
        }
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
        $scope._markAsComplete = function (isComplete) {
            if (!tryoutId || tryoutId === '0') {
                return;
            }
            //confirm('Do you want to set this program as complete?', function (yes) {
            //    if (yes) {
            //        API.post('/Scheduler/SetEvaluationComplete/' + tryoutId + '/' + isComplete, { ShowLoader: true }).then(function (res) {
            //            $scope._tryoutDetail.IsEvaluationComplete = isComplete;
            //            $scope._tryoutDetail.CompletedDate = res.Data || '';
            //        });
            //    }
            //}, {
            //    "buttons": {
            //        "cancel": "Cancel",
            //        "done": "Ok",
            //    }
            //});

            API.post('/Scheduler/SetEvaluationComplete/' + tryoutId + '/' + isComplete, { ShowLoader: true }).then(function (res) {
                $scope._tryoutDetail.IsEvaluationComplete = isComplete;
                $scope._tryoutDetail.CompletedDate = res.Data || '';
            });
        };

        $scope._skipCurrentActivity = function () {
            //confirm('Do you want to Skip?', function (done) {
            //    if (done) {
            //        var activityId = $scope._selectedActivity.ActivityId;
            //        API.post('/Scheduler/SetActivitySkip/' + tryoutId + '/' + activityId + '/' + true, { ShowLoader: true }).then(function (data) {
            //            getPbtActivityData($scope.currentActivityId);
            //        });
            //    }
            //}, {
            //    //"title": "Demo Confirm",
            //    "buttons": {
            //        "done": "Ok",
            //        "cancel": "Cancel"
            //    }
            //});

            var activityId = $scope._selectedActivity.ActivityId;
            API.post('/Scheduler/SetActivitySkip/' + tryoutId + '/' + activityId + '/' + true, { ShowLoader: true }).then(function (data) {
                getPbtActivityData($scope.currentActivityId);
            });

        };
        $scope._undoSkippedCurrentActivity = function () {
            //confirm('Do you want to Undo Skip?', function (done) {
            //    if (done) {
            //        var activityId = $scope._selectedActivity.ActivityId;
            //        API.post('/Scheduler/SetActivitySkip/' + tryoutId + '/' + activityId + '/' + false, { ShowLoader: true }).then(function (data) {
            //            getPbtActivityData($scope.currentActivityId);
            //        });
            //    }
            //}, {
            //    //"title": "Demo Confirm",
            //    "buttons": {
            //        "done": "Ok",
            //        "cancel": "Cancel"
            //    }
            //});

            var activityId = $scope._selectedActivity.ActivityId;
            API.post('/Scheduler/SetActivitySkip/' + tryoutId + '/' + activityId + '/' + false, { ShowLoader: true }).then(function (data) {
                getPbtActivityData($scope.currentActivityId);
            });
        };
        $scope._setAsCompleteCurrentActivity = function () {
            //confirm('Do you want to set this activity as complete?', function (yes) {
            //    if (yes) {
            //        var activityId = $scope._selectedActivity.ActivityId;
            //        API.post('/Scheduler/PlayerActivitySetAsComplete/' + tryoutId + '/' + activityId + '/' + true, { ShowLoader: true }).then(function (data) {
            //            getPbtActivityData($scope.currentActivityId);
            //        });
            //    }
            //}, {
            //    "buttons": {
            //        "done": "Ok",
            //        "cancel": "Cancel"
            //    }
            //});

            var activityId = $scope._selectedActivity.ActivityId;
            API.post('/Scheduler/PlayerActivitySetAsComplete/' + tryoutId + '/' + activityId + '/' + true, { ShowLoader: true }).then(function (data) {
                getPbtActivityData($scope.currentActivityId);
            });
        };
        $scope._setAsIncompleteCurrentActivity = function () {
            //confirm('Do you want to set this activity as Incomplete?', function (yes) {
            //    if (yes) {
            //        var activityId = $scope._selectedActivity.ActivityId;
            //        API.post('/Scheduler/PlayerActivitySetAsComplete/' + tryoutId + '/' + activityId + '/' + false, { ShowLoader: true }).then(function (data) {
            //            getPbtActivityData($scope.currentActivityId);
            //        });
            //    }
            //}, {
            //    "buttons": {
            //        "done": "Ok",
            //        "cancel": "Cancel"
            //    }
            //});

            var activityId = $scope._selectedActivity.ActivityId;
            API.post('/Scheduler/PlayerActivitySetAsComplete/' + tryoutId + '/' + activityId + '/' + false, { ShowLoader: true }).then(function (data) {
                getPbtActivityData($scope.currentActivityId);
            });
        };
        var loadImage = function (images) {
            $scope.imgs = [];
            for (var i = 0; i < images.length; i++) {
                $http.get(apiURL + "/activitybuilder/getimage/" + images[i].ActivityFileId, { ShowLoader: true }).then(function (response) {
                    if (response.status == 200) {
                        $scope.imgs.push({ href: "data:image/jpg;base64," + response.data.Data });
                        if ($scope.imgs.length > 0) {
                            $scope._currentActivityImg = "";
                            $scope._currentActivityImg = $scope.imgs[0].href;
                        }
                    }
                });
            }
        };
        var loadVideo = function (videos) {
            $("#videoPreview").html("");
            if (videos[0].IsUrl) {
                if (videos[0].FileUrl.indexOf('http') == -1) {
                    try {
                        //PPN.openLinkInDefBrowser('https://' + videos[0].FileUrl);
                        var sendToObj = {
                            FunctionName: "openLinkInDefBrowser",
                            EventMetaId: "",
                            EventTitle: "",
                            SurveyId: "",
                            Url: 'https://' + videos[0].FileUrl,
                            IsFromPushNotification: window.isFromPushNotification || ""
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
                        Url: videos[0].FileUrl,
                        IsFromPushNotification: window.isFromPushNotification || ""
                    };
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
        $scope.showSelectedImg = function (item) {
            if (item && item.href) {
                $scope._currentActivityImg = "";
                $scope._currentActivityImg = item.href;
            }
        };
        $scope.showImage = function (images) {
            loadImage(images);
            initSlider.callSlider('#activityImage');
        };
        $scope.activityMeasurementDelete = function (item) {
            var pbTemplateActivityId = $scope._selectedActivityData.ActivityId;
            var activitySetId = 0;
            if ($scope._selectedActivityData.UseSet) {
                activitySetId = item.ActivitySetId;
            } else {
                activitySetId = 0;
            }
            confirm('Are you sure want to delete?', function (done) {
                if (done) {
                    API.delete('/Scheduler/PlayerActivityMeasurementDelete/' + tryoutId + '/' + pbTemplateActivityId + '/' + activitySetId, { ShowLoader: true }).then(function (data) {
                        //getActivityDetailByTab($scope.currentActivityGroupId);
                        getPbtActivityData($scope.currentActivityId);
                        $timeout(function () {
                            $scope.pastLog();
                        }, 1000);
                    })
                }
            }, {
                //"title": "Demo Confirm",
                "buttons": {
                    "done": "Delete",
                    "cancel": "Cancel",
                    "isDelete": true
                }
            });
        };
        $scope.activityMeasurementDeleteUseSetFalseCase = function () {
            var pbTemplateActivityId = $scope._selectedActivityData.ActivityId;
            confirm('Are you sure want to delete?', function (done) {
                if (done) {
                    API.delete('/Scheduler/PlayerActivityMeasurementDeleteUseSetFalseCase/' + tryoutId + '/' + pbTemplateActivityId, { ShowLoader: true }).then(function (data) {
                        getPbtActivityData($scope.currentActivityId);
                    })
                }
            }, {
                //"title": "Demo Confirm",
                "buttons": {
                    "done": "Delete",
                    "cancel": "Cancel",
                    "isDelete": true
                }
            });
        };
        var setProgramSkip = function (val) {
            var message = "";
            if (val) {
                message = 'Do you want to Skip Program?';
            } else {
                message = 'Do you want to Undo Skip Program?';
            }
            confirm(message, function (done) {
                if (done) {
                    API.post('/Scheduler/SetProgramSkip/' + tryoutId + '/' + val, { ShowLoader: true }).then(function () {
                        getPlayerDetail(true);
                    });
                }
            }, {
                //"title": "Demo Confirm",
                "buttons": {
                    "done": "Ok",
                    "cancel": "Cancel"
                }
            });
        };
        $scope._setProgramSkip = function () {
            setProgramSkip(true);
        };
        $scope._setUndoProgramSkip = function () {
            setProgramSkip(false);
        };
        //Survey
        $scope._openSurveyForm = function (surveyId, eventMetaId, eventTitle) {
            try {
                PPN.goToSurvey(eventMetaId, surveyId);
            } catch (e) { }
        };
        if (eventMetaId && eventMetaId != '0') {
            getColorCodes();

            if ($scope.isCoach) {
                getTryoutPlayerList();
            }
            else {
                //getPlayerDetail();
            }
        }
        $scope.getLogDataByDate = function (date) {
            try {
                //return global.getMatchedListByProperty($scope._pastLogList, 'LoggedDate', date);

                return global.getMatchedListByProperty($scope._pastLogList, 'ActivityMeasuredDate', date);
            } catch (e) {
                return [];
            }

        }
        $scope.downloadInstructionFile = function (instructionPath) {
            PPN.downloadResource(instructionPath[0].FilePathUrl, instructionPath[0].FileName);
        };
        $scope.goToEventDetailPage = function () {
            $location.path('/eventdetail/' + $routeParams.eventMetaId);
        };
        $scope.callAccordion = function (id) {
            $(id).find('.survey-info-section-down-up >span.svg-img').toggleClass('svg-down-arrow-w-img svg-up-arrow-w-img');
            $(id).parents('.activity-section-accr').find('.activity-section-accr-body').stop().slideToggle(400);
        }
    }]);

})(angular.module('MobileViewModule'));