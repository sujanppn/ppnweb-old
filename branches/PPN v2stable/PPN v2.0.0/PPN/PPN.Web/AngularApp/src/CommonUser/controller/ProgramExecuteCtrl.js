
(function (module) {

    module.controller('ProgramExecuteCtrl', ['$scope', 'API', '$compile', '$location', 'blockUI', '$timeout', '$rootScope', '$http', 'FileService',
    function ($scope, API, $compile, $location, blockUI, $timeout, $rootScope, $http, FileService) {

        var path = $location.search();
        var userID = localStorage._UserId;//path.t;
        var eventMetaID = '';//path.e;
        var tryoutID = '';
        $scope.isCoach = localStorage._UserType == 'Coach' ? true : false;
        $scope.activityGroupsData = [];
        $scope.isProgramExecuteEnabled = false;
        $scope._tryoutDetail = {};
        $scope._activityDetail = { TotalScore: 0, AverageScore: 0 };
        var showAllInvitees = false;


        $scope.isAdminHideShow = false;
        if ($scope.isCoach)
        {
            $scope.isAdminHideShow = global.isOrgAdmin();
        }

        $scope._eventFree = 0;
        $scope._isSingUpRequred = false;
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
                $scope._isSingUpRequred = data.IsSignUpRequired;
            });
        };

        $scope.$on('eventIdForProgramExecute', function (event, data, showAllInviteesFlag) {
            eventMetaID = data.toString();
            showAllInvitees = showAllInviteesFlag === true ? true : false;
            getColorCodes();
            if ($scope.isCoach) {
                getTryoutPlayerList();
            }
            else {
                getPlayerDetail(true);
                setTimeout(function () {
                    $('#try-' + userID).addClass('active-orange');
                }, 100);
            }

            if (eventMetaID && eventMetaID != '0') {
                getEventDetail();
            }
        });

        var _orgId = 0;
        if (localStorage['_OrgId']) {
            _orgId = localStorage['_OrgId'];
        }

        $scope._userFullName = '';
        if (localStorage['_FirstName'] !== undefined && localStorage['_LastName'] !== undefined) {
            $scope._userFullName = localStorage['_FirstName'] + ' ' + localStorage['_LastName'];
        }
        var tempArry = [{ Id: 0, Value: 'None', }]

        var getPositionList = function () {
            API.get("/SportsType/GetSportPositions/1").then(function (data) {
                $scope.positionList = data;
            });
        };
        getPositionList();

        var getEvaluation = function () {
            API.get("/Scheduler/GetContractStatus/evaluation").then(function (data) {
                var temEvaluationList = [{ Id: 0, Value: 'None' }];
                for (var i = 0; i < data.length; i++) {
                    temEvaluationList.push({ Id: data[i].Id, Value: data[i].Value });
                }
                $scope.contractStatusDataSource = temEvaluationList;
            });
        }

        var getPositionDataSource = function () {
            $scope.positionDataSource = new kendo.data.DataSource({
                transport: {
                    read: function (e) {
                        var temPositionList = [{ Id: 0, Value: 'None' }];
                        for (var i = 0; i < $scope.positionList.length; i++) {
                            temPositionList.push({ Id: $scope.positionList[i].Id, Value: $scope.positionList[i].Value });
                        }
                        e.success(temPositionList);
                    }
                }
            });
        }

        $scope.searchPlayers = '';
        $scope.tryoutPlayerList = [];
        var getTryoutPlayerList = function () {
            var filterOptions = {
                Page: 1,
                PageSize: 300,
                Field: 'FullName',
                Direction: 'asc',
                EventMetaId: eventMetaID,
                PositionIdList: '',
                OwnerOrganizationId: _orgId,
                SearchText: '',
                AllInvitees: showAllInvitees,
                ShowAll: true
            };

            API.getWithParams('/scheduler/TryoutPlayerGet', filterOptions, { ShowLoader: true }).then(function (data) {

                if (data && data.Data) {
                    data = data.Data;
                    $scope.tryoutPlayerList = data['TryoutPlayers'];
                    if ($scope.tryoutPlayerList.length > 0) {
                        userID = $scope.tryoutPlayerList[0].UserId;
                        getPlayerDetail(true);
                        setTimeout(function () {
                            $('.pl-list').removeClass('active-orange');
                            $('#try-' + userID).addClass('active-orange');
                        }, 100);
                    }
                }
            });
        };

        $scope.currentTab = '';
        var currentTabId = 0;
        $scope.evalGroupActivities = [];

        var setDefaultActivitySets = function (activityList) {
            var len = activityList.length;
            for (var i = 0; i < len; i++) {
                //if no sets => save data for 1st time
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
        }

        var setActivityGroupwise = function () {
            $scope.evalGroupActivities = [];
            angular.forEach($scope._activityDetail.EvaluationGroups, function (obj) {
                var list = global.getMatchedListByProperty($scope._activityDetail.Activities, 'EvaluationGroup', obj.Value);

                if (list !== null) {
                    list = setDefaultActivitySets(list);
                    $scope.evalGroupActivities.push(list);
                }
                else {
                    $scope.evalGroupActivities.push([]);
                }
            });
        }

        var getPlayerEvaluationResults = function (isInit) {
            API.get('/Scheduler/GetPlayerEvaluationResults/' + tryoutID).then(function (data) {
                $scope.activityGroupsData = data.Data;
                if (isInit) {
                    getActivityDetailByTab(currentTabId);
                }
            });
        };

        var getActivityDetailByTab = function (actGroupId) {

            API.get('/Scheduler/GetPlayerEvaluationInfo/' + tryoutID + '/' + actGroupId).then(function (data) {

                $scope._activityDetail = {};
                if (data.Data) {
                    $scope._activityDetail = data.Data;

                    if (!isNaN($scope._activityDetail['TotalScore'])) {
                        $scope._activityDetail['TotalScore'] = Math.round($scope._activityDetail['TotalScore'] * 100) / 100;
                    }
                    if (!isNaN($scope._activityDetail['AverageScore'])) {
                        $scope._activityDetail['AverageScore'] = Math.round($scope._activityDetail['AverageScore'] * 100) / 100;
                    }
                    getEvaluationColor();
                    if ($scope._activityDetail.EvaluationGroups.length > 0) {
                        setActivityGroupwise();
                    }
                    $timeout(function () {
                        if ($scope._tryoutDetail.UseScore === true) {
                            initEvaluationKnob();
                        }
                    }, 100);
                }

            });

            /*
            $scope._activityDetail = {};
            $scope._activityDetail = global.getMatchedPropertyByProperty($scope.activityGroupsData, 'ActivityGroupId', actGroupId, null);
            
            if (!isNaN($scope._activityDetail['TotalScore'])) {
                $scope._activityDetail['TotalScore'] = Math.round($scope._activityDetail['TotalScore'] * 100) / 100;
            }
            if (!isNaN($scope._activityDetail['AverageScore'])) {
                $scope._activityDetail['AverageScore'] = Math.round($scope._activityDetail['AverageScore'] * 100) / 100;
            }
            getEvaluationColor();
            if ($scope._activityDetail.EvaluationGroups.length > 0) {
                setActivityGroupwise();
            }
            $timeout(function () {
                if ($scope._tryoutDetail.UseScore === true) {
                    initEvaluationKnob();
                }
            }, 100);
            */
        };

        var getEvaluationColor = function () {
            var tempAvgScore = $scope._activityDetail.AverageScore;
            if (tempAvgScore.toString().indexOf('.') !== -1) {
                tempAvgScore = parseInt(tempAvgScore.toString().substring(0, tempAvgScore.toString().indexOf('.')));
            }

            $scope._activityDetail['EvaluationColor'] = global.getMatchedPropertyByProperty($scope.scoreSetting['ScoreColorList'], 'EvaluationPoint', tempAvgScore, 'EvaluationColor');
        }

        var getPlayerDetail = function (isInit) {
            $scope.searchPlayers = '';
            API.get('/Scheduler/GetPlayerExecuteInfo/' + eventMetaID + '/' + userID).then(function (data) {

                data = data.Data;

                if (data !== undefined && data !== null) {
                    tryoutID = data.TryOutId;
                    //data.SportsDominants = JSON.parse(data.SportsDominants);
                    if (data.UserProfileImage === undefined || data.UserProfileImage === null || data.UserProfileImage === "") {
                        data.UserProfileImage = baseURL + '/Content/assets/images/ppn/user.jpg';
                    }

                    if (data['GraduationYear'] === null || data['GraduationYear'] === '') {
                        data['GraduationYear'] = 'N/A';
                    }

                    if (data['Weight'] === null || data['Weight'] === '') {
                        data['Weight'] = 'N/A';
                    }
                    else {
                        data['Weight'] = data['Weight'] + ' lbs';
                    }

                    if (data['HeightFeet'] === null || data['HeightFeet'] === '') {
                        data['HeightFeet'] = '0 ft.'
                    }

                    if (data['HeightInch'] === null || data['HeightInch'] === '') {
                        data['HeightInch'] = '0 inch.';
                    }

                    if (data['HeightFeet'] === '0 ft.' && data['HeightInch'] === '0 inch.') {
                        data['HeightString'] = 'N/A';
                    }
                    else {
                        data['HeightString'] = data['HeightFeet'] + ' ft. ' + data['HeightInch'] + ' inch.';
                    }

                    if (data['PositionName'] === null || data['PositionName'] === '') {
                        data['PositionName'] = '';
                    }
                    else {
                        data['PositionName'] = '(' + data['PositionName'] + ')';
                    }

                    if (data['SeasonTeamName'] === null || data['SeasonTeamName'] === '') {
                        data['SeasonTeamName'] = 'N/A';
                    }

                    $scope._tryoutDetail = data;

                    $scope._tryoutDetail.EvaluationCoaches = localStorage['_FirstName'] + ' ' + localStorage['_LastName'];

                    //$(".mytab").click(function (e) {
                    //    e.preventDefault();
                    //    $('.current').removeClass('current');
                    //    $(this).addClass('current');
                    //    currentTabId = parseInt($(this).attr('actId'));
                    //    $scope.currentTab = $(this).attr('actName');
                    //    //getPlayerEvaluationResults(true);
                    //    getActivityDetailByTab(currentTabId);
                    //});
                    //$(".mytab[actid=" + $scope._tryoutDetail.ActivityGroup[0].Id + "]").trigger("click");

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
        };

        $scope.scoreSetting = {};

        $scope.switchActivityGroupTab = function (tabId) {

            $('.mytab').removeClass('current');
            setTimeout(function () {
                $(".mytab[actid=" + tabId + "]").addClass('current');
            }, 500);
            currentTabId = parseInt(tabId);
            $scope.currentTab = $(".mytab[actid=" + tabId + "]").attr('actName');
            getActivityDetailByTab(currentTabId);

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

            if (_orgId && _orgId !== '0') {
                API.get('/OrgSettings/GetOrgEvaluationScoreSettings/' + _orgId).then(function (data) {
                    var colorList = [{ EvaluationColor: '#000', EvaluationPoint: 0, DisplayText: 'N/A' }];
                    angular.forEach(data['ScoreColorList'], function (obj, key) {
                        colorList.push({ EvaluationColor: obj.EvaluationColor, EvaluationPoint: obj.EvaluationPoint, DisplayText: obj.EvaluationPoint });
                    });
                    data['ScoreColorList'] = colorList;
                    $scope.scoreSetting = data;
                    getMeasurementValueOptions();
                });
            }
            else {
                API.get('/OrgSettings/GetPlayerEvaluationScoreSettings/' + eventMetaID).then(function (data) {
                    var colorList = [{ EvaluationColor: '#000', EvaluationPoint: 0, DisplayText: 'N/A' }];
                    angular.forEach(data['ScoreColorList'], function (obj, key) {
                        colorList.push({ EvaluationColor: obj.EvaluationColor, EvaluationPoint: obj.EvaluationPoint, DisplayText: obj.EvaluationPoint });
                    });
                    data['ScoreColorList'] = colorList;
                    $scope.scoreSetting = data;
                    getMeasurementValueOptions();
                });
            }
        }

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
                if (!obj.EvaluationPoint || obj.EvaluationPoint === '0') {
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

                if (!obj.EvaluationPoint || obj.EvaluationPoint === '0') {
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

            var totalLengthCount = 0;
            for (var i = 0; i < totalLength; i++) {

                var subTotal = $scope.calculateEvaluationPerGroup(i);
                total += subTotal;
                if (subTotal != 0) {
                    totalLengthCount = totalLengthCount + 1;
                }
                //if (subTotal === 0) {
                //    totalLength = totalLength - 1;
                //}
                //else {
                //    total += subTotal;
                //}
            }

            if (totalLengthCount < 1) {
                return 0;
            }
            else {
                return Math.round((total / totalLengthCount) * 100) / 100;
            }
        }

        $scope.saveAllData = function (isComplete) {

            if (!tryoutID || tryoutID === '0') {
                return;
            }

            var model = {
                TryoutId: tryoutID,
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
                    EvaluationPoint: obj.EvaluationPoint,
                    ActivitySets: obj.ActivitySets
                });
            });

            API.post('/Scheduler/PlayerActivityMeasurementUpdate', JSON.stringify(model)).then(function (data) {
                getActivityDetailByTab(currentTabId);
                if (isComplete) {
                    API.post('/Scheduler/SetEvaluationComplete/' + tryoutID + '/' + isComplete).then(function (res) {
                        $scope._tryoutDetail.IsEvaluationComplete = isComplete;
                        $scope._tryoutDetail.CompletedDate = res.Data || '';
                    });
                }
            });

        }

        //Show activity detail
        $scope._previewActivity = function (ptActivityId, activityId) {

            if (ptActivityId) {
                $scope.$broadcast('ActivityPreview', ptActivityId, activityId);
            }
            else {
                alert("Premission denied.");
            }
        };

        //Load player list
        $scope.loadPlayerData = function (userId, e) {
            userID = userId;
            $('.pl-list').removeClass('active-orange');
            $(e.target).closest('.pl-list').addClass('active-orange');
            getPlayerDetail(false);
            //location.hash = '/playerevaluation?e=' + eventMetaID + '&t=' + userId;
        };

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
                width: 200,
                height: 200,
                thickness: .2,
                fgColor: $scope._activityDetail['EvaluationColor'] || '#000',
                displayInput: false
            }

            var knobHtml = '<label style="color: ' + $scope._activityDetail['EvaluationColor'] + ' !important">{{_activityDetail.AverageScore}}</label>' +
            '<knob knob-data="_activityDetail.TotalScore" knob-options="knobOptionsEvalScore" class="dial"></knob>';

            var element = $('.customKnob.cstKnb-evaluation').html('').append(knobHtml);
            $compile(element.contents())($scope);
        }

        $scope._markAsComplete = function (isComplete) {
            if (!tryoutID || tryoutID === '0') {
                return;
            }

            if (isComplete) {
                $scope.saveAllData(true);
            }
            else {
                API.post('/Scheduler/SetEvaluationComplete/' + tryoutID + '/' + isComplete).then(function (res) {
                    $scope._tryoutDetail.IsEvaluationComplete = isComplete;
                    $scope._tryoutDetail.CompletedDate = res.Data || '';
                });
            }


        };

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
            for (var i = 0; i < images.length; i++) {
                $http.get(apiURL + "/activitybuilder/getimage/" + images[i].ActivityFileId).then(function (response) {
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

        //Add player section
        $scope._getPlayerListSlider = function () {
            var data = {};
            data.EventFee = $scope._eventFree;
            data.EventMetaId = eventMetaID;
            data.IsSingUpRequred = $scope._isSingUpRequred;
            $scope.$broadcast('openPlayersListSlider', data, getTryoutPlayerList);
        };

        //end add player section
        $(window).resize(function () {
            var winHeight = $(window).height(),
                winWidth = $(window).width(),
                slideWidth;
            $('.popupSlide').each(function (elem) {
                size = $(this).attr('size');
                if (size == 'L') {
                    slideWidth = '95%';
                } else if (size == 'M') {
                    slideWidth = '75%';
                } else {
                    slideWidth = '50%';
                }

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

    module.controller('AddPlayerInProgramExecuteCtrl', ['$scope', 'API', '$compile', '$location', '$timeout', 'CommonLookupService', '$interval', 'dialogService', '$filter',
    function ($scope, API, $compile, $location, $timeout, CommonLookupService, $interval, dialogService, $filter) {

        var _orgId = 0;
        if (localStorage['_OrgId']) {
            _orgId = localStorage['_OrgId'];
        }

        $scope.addPlayer = {};
        //$scope.addPlayer.CurrentSeasonOnly = false;
        //$scope.addPlayer.Type = false;

        var getPlayersDataSource = function () {
            var playersList = {
                dataSource: {
                    schema: {
                        data: function (data) {
                            var dataList = data["TeamAndPlayers"];
                            return dataList || [];
                        },
                        total: function (data) {
                            return data["Pagination"].TotalRecords || 0;
                        }
                    },
                    transport: {
                        read: function (e) {
                            var dir = "";
                            var field = "";
                            if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                field = e.data.sort[0].field;
                                dir = e.data.sort[0].dir;
                            }
                            var filterOptions = {};
                            filterOptions.SearchText = $scope.addPlayer.Name ? $scope.addPlayer.Name : '';
                            filterOptions.Type = 'P';
                            filterOptions.FromCurrentSeasonOnly = false;
                            filterOptions.OrganizationId = _orgId;
                            filterOptions.Page = e.data.page,
                            filterOptions.PageSize = e.data.pageSize,
                            filterOptions.Dir = dir,
                            filterOptions.Field = field,
                            API.getWithParams('/Scheduler/GetTeamsAndPlayersV2', filterOptions).then(function (data) {
                                e.success(data["Data"]);
                            });
                        }
                    },
                    pageSize: 20,
                    serverPaging: true,
                    serverSorting: true
                },
                rowTemplate: kendo.template($("#playerListTemplate").html()),
                sortable: true,
                pageable: {
                    pageSize: 20,
                    pageSizes: [20, 50, 100, 200],
                    refresh: true,
                    messages: {
                        itemsPerPage: ""
                    }
                },
                columns: [{
                    title: "Name",
                    field: "Name",
                    width: "50%"
                }, {
                    title: "Member Type",
                    field: "InviteeType",
                    width: "15%"
                }, {
                    title: "Date Of Birth",
                    field: "BirthDate",
                    width: "15%"
                }, {
                    title: "Graduation Year",
                    field: "GraduationYear",
                    width: "15%"
                },
                {
                    title: "Position",
                    field: "PlayerPosition",
                    width: "15%"
                }, {
                    title: "",
                    field: "",
                    width: "15%"
                }
                ],
            }
            return playersList;
        };
        $scope._eventFee = 0;
        $scope._eventMetaId = 0;
        $scope._isSingUpRequred = false;

        var call = false;
        var callBackFunction = null;
        $scope.$on('openPlayersListSlider', function (evt, parms, callBack) {

            $scope._eventFee = 0;
            $scope._eventMetaId = 0;
            callBackFunction = callBack;
            if (parms.EventFee > 0) {
                $scope._eventFee = parms.EventFee;
            }
            else {
                $scope._eventFee = 0;
            }
            if (parms.EventMetaId > 0) {
                $scope._eventMetaId = parms.EventMetaId;
            }
            $scope.addPlayer.Name = "";
            if (!call) {
                $scope.players_kOptions = getPlayersDataSource();
                call = true;
            } else {
                $scope.searchByPlayerName();
            }
            $scope._isSingUpRequred = parms.IsSingUpRequred;
            global.slideModalShow('#addPlayerInProgramExecuteSlider', '.page-header', 'M');

        });

        $scope.addPlayerInProgramExecuteSliderCloseBt = function () {
            global.slideModalShow('#addPlayerInProgramExecuteSlider', '.page-header', 'M');
            $('#addPlayerInProgramExecuteSlider.popupSlide').removeAttr('size');
        };

        $scope.addPlayerInProgramExecuteSliderCompExp = function () {
            global.slideModalMinMax('#addPlayerInProgramExecuteSlider', '.page-header');
        };

        $scope.searchByPlayerName = function () {
            var grid = $("#playersTemplateGrid").data("kendoGrid");
            grid.dataSource.page(1);
            // $("#playersTemplateGrid").data("kendoGrid").dataSource.read();
        }

        var _userId = 0;
        $scope.getUserDetails = function (item) {

            if ($scope._eventFee > 0) {
                var data = {};
                data.TotalAmount = $scope._eventFee;
                _userId = item.UserId;
                $scope._paymentSliderOpen(data);
            } else {
                if (!$scope._eventMetaId) {
                    return;
                }
                if (confirm("Are you sure you want to sign up for this event?")) {
                    var model = {};
                    if ($scope._isSingUpRequred) {
                        model.AcceptType = "S";
                    } else {
                        model.AcceptType = "A";
                    }
                    model.EventMetaId = $scope._eventMetaId;
                    model.UserId = item.UserId;
                    API.post('/Scheduler/EventSignupUpdate', model).then(function (data) {
                        if (callBackFunction) {
                            callBackFunction();
                        }
                    });
                }
            }

        }

        //payment process
        $scope._timer = "10:00";
        var timerSeconds = 600; // 10 mins
        var interval;

        $scope.chkTermsPolicies = false;
        $scope.cc = {};
        var init = function () {
            $scope.cc = {
                CreditCardNumber: "",
                CardExpirationMonth: "",
                CardExpirationYear: "",
                CardName: "",
                CardCvv2: "",
                TotalAmount: 0,
                OrganizationId: _orgId,
                BillingAddressId: "",
                OrgLicenseBillIds: '',
                isCreditCardNumberValid: false
            };
        }

        $timeout(function () {
            init();
        }, 1000)

        $scope.isCreditCardNumberValid = false;

        //$scope.creditCardPayment = function () {
        //    if (confirm("Do you want to proceed with the payment?")) {
        //        var saveObj = {
        //            OrganizationId: _orgId,
        //            TotalAmount: ($scope.cc.TotalAmount > 0) ? $scope.cc.TotalAmount : 0,
        //            Remarks: "",
        //            PaymentMethodSystemName: "",
        //            CardType: "",
        //            CardName: $scope.cc.CardName,
        //            BillingAddressId: $scope.cc.BillingAddressId,
        //            CreditCardNumber: ($scope.isCreditCardNumberValid) ? $scope.cc.CreditCardNumber : "",
        //            CardCvv2: $scope.cc.CardCvv2,
        //            CardExpirationMonth: $scope.cc.CardExpirationMonth,
        //            CardExpirationYear: $scope.cc.CardExpirationYear
        //        };
        //        API.post("/License/BillPaymentUpdate", JSON.stringify(saveObj)).then(function (data) {
        //            alert("Thank you for your payment.");
        //            global.slideModalShow('#creditCardInfoSlider', '.page-header', 'S');
        //            init();
        //            setTimeout(function () { location.reload(); }, 500);
        //        });
        //    }
        //}

        $scope.onSelectedAddressChange = function () {
            if ($scope.cc.BillingAddressId == -1) {
                global.slideModalShow('#addressSlider', '.page-header', 'M');
            }
        }

        $scope.creditCardInfoPESliderCompExp = function () {
            global.slideModalMinMax('#creditCardInfoPESlider', '.page-header', 'S');
        }

        $scope.creditCardInfoPESliderCloseBtn = function () {
            global.slideModalShow('#creditCardInfoPESlider', '.page-header', 'S');
        }

        $scope.addressSliderCompExp = function () {
            global.slideModalMinMax('#addressSlider', '.page-header', 'M');
        }

        $scope.addressSliderCloseBtn = function () {
            $scope.cc.BillingAddressId = "";
            global.slideModalShow('#addressSlider', '.page-header', 'M');
        }

        $scope.validYearLookupForCC = CommonLookupService.validYearLookupForCreditCard();

        $scope._totalDueAmountPayment = function (totalDueAmt) {
            var item = {};
            item.TotalAmount = totalDueAmt;
            item.BillId = $scope._orgLicenseBillIds;
            $scope._paymentSliderOpen(item);
        };

        $scope._paymentSliderOpen = function (item) {
            init();
            initDiscount();

            $scope.cc.TotalAmount = item.TotalAmount;
            getAddressList(true);
            $scope._applyDiscountCoupon(true);
            global.slideModalShow('#creditCardInfoPESlider', '.page-header', 'S');
            if (interval) {
                $interval.cancel(interval);
            }

            timerSeconds = 600;
            $scope._timer = "10:00";

            interval = $interval(function () {
                timerSeconds -= 1;
                $scope._timer = '0' + parseInt(timerSeconds / 60) + ':' + ((timerSeconds % 60) < 10 ? ('0' + (timerSeconds % 60)) : (timerSeconds % 60));
            }, 999, 600);

        };

        $scope.getchkTermsPolicies = function (val) {
            $scope.chkTermsPolicies = val;
        };


        //Discount coupon

        //$scope._discountAmount = 0;
        //$scope.totalAmountBeforeDiscount = 0;
        //$scope.dCode.CouponCode = "";
        //$scope.showAddDiscountCoupon = true;

        $scope.dCode = {
            DiscountAmount: 0,
            TotalAmountBeforeDiscount: 0,
            CouponCode: '',
            ShowAddDiscountCoupon: true
        };

        var initDiscount = function () {
            $scope.dCode = {
                DiscountAmount: 0,
                TotalAmountBeforeDiscount: 0,
                CouponCode: '',
                ShowAddDiscountCoupon: true
            };
        }; initDiscount();


        //Payment
        $scope.creditCardPayment = function () {
            if (!$scope.chkTermsPolicies) {
                alert("Please accept terms & policies to proceed.");
                return;
            }
            dialogService.showDialog('Payment Confirmation', 'Do you want to proceed with the payment?')
            .then(function () {
                // yes
                var autoSignUpForEvent = true; //($scope.eventParams.AutoSignUpForEvent === undefined || $scope.eventParams.AutoSignUpForEvent === null) ? true : $scope.eventParams.AutoSignUpForEvent;
                var saveObj = {
                    TotalAmount: ($scope.cc.TotalAmount > 0) ? $scope.cc.TotalAmount : 0,
                    Remarks: "Event sign up",
                    PaymentMethodSystemName: "CreditCard",
                    CardType: "",
                    CardName: $scope.cc.CardName,
                    BillingAddressId: $scope.cc.BillingAddressId,
                    CreditCardNumber: ($scope.cc.isCreditCardNumberValid) ? $scope.cc.CreditCardNumber : "",
                    CardCvv2: $scope.cc.CardCvv2,
                    CardExpirationMonth: $scope.cc.CardExpirationMonth,
                    CardExpirationYear: $scope.cc.CardExpirationYear,
                    AutoSignUpForEvent: autoSignUpForEvent,
                    CouponCode: $scope.dCode.CouponCode,
                    UserId: _userId,
                    EventMetaId: $scope._eventMetaId
                };

                API.post("/Scheduler/EventPaymentUpdate", JSON.stringify(saveObj)).then(function (data) {
                    $scope._confirmationNumber = data.Data;
                    $scope.paymentSuccessMsgSlider();


                    if (callBackFunction) {
                        callBackFunction();
                    }

                });
            }, function (res) {

            });
        }
        // payment success msg
        $scope.paymentSuccessMsgSlider = function () {
            $scope.creditCardInfoPESliderCloseBtn();
            global.slideModalShow('#evtPaymentMsgSlider', '.page-header', 'S');
        }

        $scope.cashOrChequePayment = function () {
            dialogService.showDialog('Payment Confirmation', 'Do you want to proceed with check or cash payment?')
            .then(function () {
                //yes
                var autoSignUpForEvent = true;
                var saveObj = {
                    AutoSignUpForEvent: autoSignUpForEvent,
                    CouponCode: $scope.dCode.CouponCode
                };
                saveObj.EventMetaId = $scope._eventMetaId;
                saveObj.UserId = _userId;

                API.post("/Scheduler/EventPaymentUpdateCashCheque", JSON.stringify(saveObj)).then(function (data) {
                    global.slideModalShow('#creditCardInfoPESlider', '.page-header', 'L');
                    //setTimeout(function () { location.reload(); }, 500);

                    if (callBackFunction) {
                        callBackFunction();
                    }
                });
            });
        }

        $scope._applyDiscountCoupon = function (removeCoupon) {

            if (!removeCoupon && !$scope.dCode.CouponCode) {
                return;
            }
            if (removeCoupon) {
                $scope.dCode.CouponCode = "";
            }
            var couponCode = $scope.dCode.CouponCode;
            var eventMetaId = $scope._eventMetaId;
            var eventFeeUrl = "";

            eventFeeUrl = "/Scheduler/GetEventFee/" + eventMetaId + "?couponCode=" + couponCode;

            API.get(eventFeeUrl, { ShowLoader: true }).then(function (data) {
                data = data.Data;
                if (data) {
                    $scope.dCode.TotalAmountBeforeDiscount = $filter('number')($scope.cc.TotalAmount, 2).replace(',', '');
                    $scope.cc.TotalAmount = $filter('number')(data.CheckOutPrice, 2).replace(',', '');
                    $scope.dCode.DiscountAmount = $filter('number')(data.DiscountAmount, 2).replace(',', '');
                    if (removeCoupon) {
                        $scope.dCode.ShowAddDiscountCoupon = true;
                        $scope.dCode.CouponCode = "";
                    }
                    else {
                        $scope.dCode.ShowAddDiscountCoupon = false;
                    }

                }

            }, function (data) {
                $scope.dCode.CouponCode = "";
            });
        }
        //end payment slider

        //Address section
        $scope._newAddress = {
            AddressId: 0,
            StreetNumber: '',
            StreetAddress: '',
            ApartmentSuite: '',
            City: '',
            StateProvince: '',
            ZipPostalCode: '',
            Country: '',
            AddressTypeId: '',
            AddressType: '',
            FirstName: "",
            LastName: "",
            PhoneNumber: "",
            Email: "",
            OrganizationId: _orgId,
            UserId: ''
        };



        var initAddress = function () {

        };

        $scope.countryList = [];
        $scope.stateList = [];
        $scope.addressTypeList = [];
        $scope.addressList = [];

        var getCountryList = function () {
            API.get("/Values/GetCountry").then(function (data) {
                $scope.countryList = data;
                $scope._newAddress.Country = ($scope.countryList.length > 0) ? $scope.countryList[0].Id : '';
                $scope.onSelectedCountryChange($scope._newAddress.Country);
            });
        }

        $scope.onSelectedCountryChange = function (countryId) {
            if (!countryId) {
                return;
            }
            API.get("/Values/GetState/" + countryId).then(function (data) {
                $scope.stateList = data;
                $scope._newAddress.StateProvince = ($scope.stateList.length > 0) ? $scope.stateList[0].Id : '';
            });
        }

        var getAddressList = function (init) {

            var model = {
                OrgId: _orgId,
                UserId: _userId,
                BillingOnly: true,
            };
            API.getWithParams("/Profile/GetUserAddressDdl", model).then(function (data) {

                $scope.addressList = data.Data;
                $scope.addressList.push({ Id: -1, Value: "Add New Address" });
                if ($scope.addressList.length === 1) {

                    global.slideModalShow('#addressSlider', '.page-header', 'M');
                }
                if (init) {
                    $scope.cc.BillingAddressId = $scope.addressList[0].Id;
                }
            });
        }

        $scope.evtPaymentMsgSliderCloseBtn = function () {
            global.slideModalShow('#evtPaymentMsgSlider', '.page-header', 'S');
            paymentSuccessMsgClose();
        }

        var getAddressTypeList = function () {
            API.get("/Values/GetAddressType").then(function (data) {
                $scope.addressTypeList = data;
                var tempAddressId = global.getMatchedPropertyByProperty($scope.addressTypeList, 'Value', 'Billing', 'Id');
                $scope._newAddress.AddressTypeId = (tempAddressId) ? tempAddressId : '';
            });
        }
        getCountryList();
        getAddressTypeList();

        $scope._saveAddress = function () {
            if ($scope._newAddress.PhoneNumber) {
                $scope._newAddress.PhoneNumber = global.removeSpecialCharsFromNumber($scope._newAddress.PhoneNumber);
            }
            $scope._newAddress.UserId = _userId;

            API.post("/Profile/SaveUserAddress", JSON.stringify($scope._newAddress)).then(function (data) {
                getAddressList(false);
                $scope.cc.BillingAddressId = data.Data;
                global.slideModalShow('#addressSlider', '.page-header', 'M');


                $scope._newAddress.AddressId = 0;
                $scope._newAddress.StreetNumber = "";
                $scope._newAddress.StreetAddress = "";
                $scope._newAddress.City = "";
                $scope._newAddress.ApartmentSuite = "";
                $scope._newAddress.FirstName = "";
                $scope._newAddress.LastName = "";
                $scope._newAddress.Email = "";

            });
        }

        // end Address section

    }]);

})(angular.module('ProgramExecuteModule', []));