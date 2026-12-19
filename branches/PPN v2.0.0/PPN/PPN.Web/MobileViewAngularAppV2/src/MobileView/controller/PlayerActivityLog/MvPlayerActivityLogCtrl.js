(function (module) {

    module.controller('MvPlayerActivityLogCtrl', MvPlayerActivityLogCtrl);

    MvPlayerActivityLogCtrl.$inject = ['$scope', 'API', '$compile', '$location', '$filter', '$timeout'];

    function MvPlayerActivityLogCtrl($scope, API, $compile, $location, $filter, $timeout) {

        $scope.goToNetiveApp = function () {
            var obj = {
                FunctionName: "playerActivityLog",
                EventMetaId: "",
                EventTitle: "",
                SurveyId: ""
            };
            PPN.exitWebView(JSON.stringify(obj));
        };

        window.document.title = "Activity Log";
        $scope.viewListModel = {
            OrganizationList: [],
        };

        $scope.viewModel = {
            SelectedOrgId: 0,
            Description: '',
        };

        var pageNumber = 1;
        var pageSize = 500;


        $scope.FilterModel = {};
        $scope._listActivity = [];
        $scope.pBActivityList = [];
        var filterOptions = {};

        // if parent 
        if (localStorage._UserType) {
            $scope._userType = localStorage._UserType;
        }
        var _selectedChildUserId = 0;
        var _selectedSportsId = 0;
        var _isParent = false;
        if ($scope._userType === "Parent") {
            _isParent = true;
            _selectedChildUserId = localStorageService.getSelectdChildUserId();
            _selectedSportsId = localStorage['_SelectedSportsId'];
        }
        // end if parent

        $scope.viewAddUpdateModel = {
            Id: '',
            //OrgId: $scope.viewModel.SelectedOrgId,
            OrgId: 0,
            Description: '',
            MeasurementRep: '',
            PBActivityId: 0,
            MeasuredValue1: '',
            MeasuredValue2: '',
            MeasuredValue3: '',
            Date: moment(new Date()).format("MM/DD/YYYY")
        };

        var initViewAddUpdateModel = function () {
            $scope.viewAddUpdateModel = {
                Id: '',
                OrgId: $scope.viewListModel.OrganizationList[0].OrganizationId,
                Description: '',
                MeasurementRep: '',
                PBActivityId: 0,
                MeasuredValue1: '',
                MeasuredValue2: '',
                MeasuredValue3: '',
                Date: moment(new Date()).format("MM/DD/YYYY")
            };
        };

        function getOrgList() {

            var url = "/Profile/PlayerOrganizationsGet";
            if (_isParent)
                url = "/Profile/PlayerOrganizationsGet?userId=" + _selectedChildUserId;

            API.get(url, { ShowLoader: true }).then(function (data) {

                data = data.Data;
                if (data) {
                    $scope.viewListModel.OrganizationList = data;
                    if (data.length) {
                        $scope.viewModel.SelectedOrgId = $scope.viewListModel.OrganizationList[0].OrganizationId;
                        $scope.viewAddUpdateModel.OrgId = $scope.viewListModel.OrganizationList[0].OrganizationId;
                        getActivityList();
                    }
                }
            });
        };
        getOrgList();


        $scope._listActivity = [];

        //Player activity Log Allowed
        function getPBActivityList() {
            //$scope.pBActivityList = [];
            if (!$scope.viewModel.SelectedOrgId)
                return;
            var url = "/activitybuilder/PlayerActivityLogAllowedGet/" + $scope.viewAddUpdateModel.OrgId;
            API.get(url, { ShowLoader: true }).then(function (data) {
                data = data.Data;
                if (data) {
                    $scope.pBActivityList = data;
                    //$scope.pBActivityList.push({ "PBActivityId": -1, "ActivityName": "none" });
                    $scope.click = function (MyData) {
                        alert(JSON.stringify(MyData));
                    };
                }

            });
        };

        function dmyOrdA(a, b) { return myDate(a) - myDate(b); };
        function dmyOrdD(a, b) { return myDate(b) - myDate(a); };
        function myDate(s) { var a = s.split(/-|\//); return new Date(a[2], a[1] - 1, a[0]); };
        $scope._currentLogDates = [];
        var getActivityList = function () {
            var dir = "asc";
            if (!$scope.viewModel.SelectedOrgId)
                return;
            var filterOptions = {
                PageNumber: pageNumber,
                PageSize: pageSize,
                OrgId: $scope.viewModel.SelectedOrgId,
                SearchText: $scope.FilterModel.SearchText
            };
            $scope._logDates = [];
            $scope._listActivity = [];
            $scope._newActivityList = [];
            API.getWithParams('/activitybuilder/PlayerDailyActivityLogGet', filterOptions, { ShowLoader: true }).then(function (data) {

                if (data && data.Data) {
                    modelEvent = data;
                }

                //console.log(JSON.stringify(data.Data.DailyActivityLog));

                if (data && data.Data && data.Data.DailyActivityLog) {
                    angular.forEach(data.Data.DailyActivityLog, function (item, key) {

                        item.Date = $filter('date')(moment.utc(item.Date), "MM/dd/yyyy");
                        //console.log(JSON.stringify(item));
                        $scope._listActivity.push(item);

                    });

                    $scope._newActivityList = [];
                    angular.copy($scope._listActivity, $scope._newActivityList);


                    $scope._logDates = [];
                    for (var i = 0; i < $scope._newActivityList.length; i++) {
                        $scope._newActivityList[i].Date = moment.utc($scope._newActivityList[i].Date).format("MM/DD/YYYY");
                        if ($scope._logDates.indexOf(moment.utc($scope._newActivityList[i].Date).format("MM/DD/YYYY")) < 0) {
                            var formatedDate = moment.utc($scope._newActivityList[i].Date).format("MM/DD/YYYY");

                            $scope._logDates.push(formatedDate);
                        }
                        $scope._newActivityList[i].Date = moment.utc($scope._newActivityList[i].Date).format("MM/DD/YYYY");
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
            }, function (err) {
                console.log('error');
                console.log(data);
            });
        };

        $scope.getDataByDate = function (date) {
            try {
                var tempList = [];
                $scope.images = $filter('orderBy')($scope.images, 'orgName');
                tempList = global.getMatchedListByProperty($scope._newActivityList, 'Date', date);
                return $filter('orderBy')(tempList, '-Id');
                //return global.getMatchedListByProperty($scope._newActivityList, 'Date', date);
            } catch (e) {
                return [];
            }
        }

        $scope.openAddActivityLog = function (viewModel) {
            if (!$scope.viewListModel.OrganizationList.length) {
                return;
            }
            initViewAddUpdateModel();
            $scope.viewAddUpdateModel.OrgId = viewModel.SelectedOrgId;
            $scope._orgChange($scope.viewAddUpdateModel.OrgId);
            getPBActivityList();
            initSlider.callSlider('#LogEntryAddUpdateSlider');
        }


        $scope.addUpdateActivityLogEntry = function () {
            var model = {
                Id: $scope.viewAddUpdateModel.Id,
                OrgId: $scope.viewAddUpdateModel.OrgId,
                Date: $scope.viewAddUpdateModel.Date,
                Description: $scope.viewAddUpdateModel.Description,
                MeasurementRep: $scope.viewAddUpdateModel.MeasurementRep,
                UserId: 0,
                PBActivityId: $scope.viewAddUpdateModel.PBActivityId,
                MeasuredValue1: $scope.viewAddUpdateModel.MeasuredValue1,
                MeasuredValue2: $scope.viewAddUpdateModel.MeasuredValue2,
                MeasuredValue3: $scope.viewAddUpdateModel.MeasuredValue3
                //OrganizationName: $scope.viewAddUpdateModel.OrganizationName
            };

            if ($scope.viewAddUpdateModel.PBActivityId) {
                if ($scope.currentActivity.MeasurementUnitShortName1 === 'Yes/No') {
                    model.MeasuredValue1 = $scope.viewAddUpdateModel.MeasuredValue1 == true ? 1 : 0;
                }
                if ($scope.currentActivity.MeasurementUnitShortName2 === 'Yes/No') {
                    model.MeasuredValue2 = $scope.viewAddUpdateModel.MeasuredValue2 == true ? 1 : 0;
                }
                if ($scope.currentActivity.MeasurementUnitShortName3 === 'Yes/No') {
                    model.MeasuredValue3 = $scope.viewAddUpdateModel.MeasuredValue3 == true ? 1 : 0;
                }
                if (!$scope.currentActivity.MeasurementName1)
                    model.MeasuredValue1 = '';
                if (!$scope.currentActivity.MeasurementName2)
                    model.MeasuredValue2 = '';
                if (!$scope.currentActivity.MeasurementName3)
                    model.MeasuredValue3 = '';

            }
            else {
                model.MeasuredValue1 = '';
                model.MeasuredValue2 = '';
                model.MeasuredValue3 = '';
            }

            if (_isParent)
                model.UserId = _selectedChildUserId;

            API.post('/activitybuilder/PlayerDailyActivityLogUpdate', model).then(function (data) {
                initViewAddUpdateModel();
                $scope._listActivity = [];
                getActivityList();
            });
        };


        $scope._updateActivityLogEntryes = function (item) {
            angular.copy(item, $scope.viewAddUpdateModel);
            $scope._orgChange(item.OrgId, false, false);
            if (item.PBActivityId) {
                // setTimeout(function () {

                setCurrentPBActivity($scope.viewAddUpdateModel.PBActivityId);

                if ($scope.currentActivity) {
                    if ($scope.currentActivity.MeasurementUnitShortName1 === 'Yes/No') {
                        $scope.viewAddUpdateModel.MeasuredValue1 = item.MeasuredValue1 == 1 ? true : false;
                    }
                    if ($scope.currentActivity.MeasurementUnitShortName2 === 'Yes/No') {
                        $scope.viewAddUpdateModel.MeasuredValue2 = item.MeasuredValue2 == 1 ? true : false;
                    }
                    if ($scope.currentActivity.MeasurementUnitShortName3 === 'Yes/No') {
                        $scope.viewAddUpdateModel.MeasuredValue3 = item.MeasuredValue3 == 1 ? true : false;
                    }
                }
                //}, 1000);
            }
            else {
                $scope.currentActivity = '';
            }
            initSlider.callSlider('#LogEntryAddUpdateSlider');
        };

        $scope._deletActivityLogEntryesOk = function (id, _selectedChildUserId) {
            $('#confirmAlertModal').modal('hide');

            var url = '/activitybuilder/PlayerDailyActivityLogDelete/' + id;

            if (_isParent)
                url = '/activitybuilder/PlayerDailyActivityLogDelete/' + id + '/' + _selectedChildUserId;

            API.delete(url).then(function (data) {
                $scope._logDates = [];
                getActivityList();
            });
        }

        $scope._deletActivityLogEntryes = function (item) {

            //if (confirm('Are you sure want to delete?')) {
            //    var url = '/activitybuilder/PlayerDailyActivityLogDelete/' + item.Id;

            //    if (_isParent)
            //        url = '/activitybuilder/PlayerDailyActivityLogDelete/' + item.Id + '/' + _selectedChildUserId;

            //    API.delete(url).then(function (data) {

            //    });
            //}


            var confirmMsg = 'Are you sure want to delete?';
            var signUpCancelBtnHtml = "";

            signUpCancelBtnHtml = '<span class="custom-action-btn btn-ok"';
            signUpCancelBtnHtml += "ng-click=_deletActivityLogEntryesOk(" + "'" + item.Id + "'" + "" + "," + "" + "'" + _selectedChildUserId + "'" + ")";
            signUpCancelBtnHtml += ">Ok</span>";

            $("#messageBodyId").html("").append(confirmMsg);
            $("#saveBtnAppend").html("").append(signUpCancelBtnHtml);

            $compile($("#confirmAlertModal").contents())($scope);

            $('#confirmAlertModal').modal('show');


        };

        //Activity description dropdown group
        // $scope._activityDescription = "";

        //$scope.activityDescriptionJson = [
        //    {
        //        DisplayName: "1.3 Skipping With Arm Circle",
        //        Description: "Skipping With Arm Circle",
        //        Group: "Dynamic Warm Ups"
        //    },
        //    {
        //        DisplayName: "1.3 Skipping with Arm Flaps",
        //        Description: "Skipping with Arm Flaps",
        //        Group: "Dynamic Warm Ups"
        //    },
        //    {
        //        DisplayName: "1.3 Skipping Backwards with Backward Arm Circles",
        //        Description: "Skipping Backwards with Backward Arm Circles",
        //        Group: "Dynamic Warm Ups"
        //    },
        //    {
        //        DisplayName: "1.6 Jumping Jacks",
        //        Description: "Jumping Jacks",
        //        Group: "Dynamic Warm Ups"
        //    },
        //    {
        //        DisplayName: "1.4 & 3.3 Walking Lunges Forward",
        //        Description: "Walking Lunges Forward",
        //        Group: "Dynamic Warm Ups"
        //    },
        //    {
        //        DisplayName: "1.4 & 3.3 Walking Lunges Backwards",
        //        Description: "Walking Lunges Backwards",
        //        Group: "Dynamic Warm Ups"
        //    },
        //    {
        //        DisplayName: "3.6 Toe Touches",
        //        Description: "Toe Touches",
        //        Group: "Dynamic Warm Ups"
        //    },
        //    {
        //        DisplayName: "1.3 Butt Kicks",
        //        Description: "Butt Kicks",
        //        Group: "Dynamic Warm Ups"
        //    },
        //    {
        //        DisplayName: "1.3 High Knees In Place",
        //        Description: "High Knees In Place",
        //        Group: "Dynamic Warm Ups"
        //    },
        //    {
        //        DisplayName: "1.3 High Knees Lateral",
        //        Description: "High Knees Lateral",
        //        Group: "Dynamic Warm Ups"
        //    },
        //    {
        //        DisplayName: "3.7 Run In Place",
        //        Description: "Run In Place",
        //        Group: "Dynamic Warm Ups"
        //    },
        //    //{
        //    //    DisplayName: "Other",
        //    //    Description: "Other",
        //    //    Group: "Dynamic Warm Ups"
        //    //},
        //    {
        //        DisplayName: "4.1 Calf Raises",
        //        Description: "Calf Raises",
        //        Group: "Flexibility"
        //    },
        //    {
        //        DisplayName: "4.1 Arms Over Head Stretch To Each Side",
        //        Description: "Arms Over Head Stretch To Each Side",
        //        Group: "Flexibility"
        //    },
        //    {
        //        DisplayName: "3.6 Standing Feet Together Touch Toes",
        //        Description: "Standing Feet Together Touch Toes",
        //        Group: "Flexibility"
        //    },
        //    {
        //        DisplayName: "4.1 Yoga- Various",
        //        Description: "Yoga- Various",
        //        Group: "Flexibility"
        //    },
        //    {
        //        DisplayName: "1.7 Planks",
        //        Description: "Planks",
        //        Group: "Flexibility"
        //    },
        //    {
        //        DisplayName: "3.5 Straddle Stretch",
        //        Description: "Straddle Stretch",
        //        Group: "Flexibility"
        //    },
        //    {
        //        DisplayName: "3.6 Seated Toe Touch",
        //        Description: "Seated Toe Touch",
        //        Group: "Flexibility"
        //    },
        //    {
        //        DisplayName: "2.1 Trunk and Hip Flexion Large Body Circles",
        //        Description: "Trunk and Hip Flexion Large Body Circles",
        //        Group: "Flexibility"
        //    },
        //    {
        //        DisplayName: "3.6 & 5.5 Partner Stretch",
        //        Description: "Partner Stretch",
        //        Group: "Flexibility"
        //    },
        //    {
        //        DisplayName: "2.1 & 3.5 Flex To Opposite Leg",
        //        Description: "Flex To Opposite Leg",
        //        Group: "Flexibility"
        //    },
        //    {
        //        DisplayName: "3.6 Sea Lion Stretch",
        //        Description: "Sea Lion Stretch",
        //        Group: "Flexibility"
        //    },
        //    //{
        //    //    DisplayName: "Other",
        //    //    Description: "Other",
        //    //    Group: "Flexibility"
        //    //},
        //    {
        //        DisplayName: "1.3 Box Jumps",
        //        Description: "Box Jumps",
        //        Group: "Structural Integrity"
        //    },
        //    {
        //        DisplayName: "1.8 Single Leg Jumps",
        //        Description: "Single Leg Jumps",
        //        Group: "Structural Integrity"
        //    },
        //    {
        //        DisplayName: "1.5 Broad Jumps",
        //        Description: "Broad Jumps",
        //        Group: "Structural Integrity"
        //    },
        //    {
        //        DisplayName: "1.9 Vertical Jumps",
        //        Description: "Vertical Jumps",
        //        Group: "Structural Integrity"
        //    },
        //    {
        //        DisplayName: "3.3 Push Ups",
        //        Description: "Push Ups",
        //        Group: "Structural Integrity"
        //    },
        //    {
        //        DisplayName: "3.3 & 3.4 Sit Ups",
        //        Description: "Sit Ups",
        //        Group: "Structural Integrity"
        //    },
        //    {
        //        DisplayName: "1.3 Back Pedal",
        //        Description: "Back Pedal",
        //        Group: "Structural Integrity"
        //    },
        //    {
        //        DisplayName: "1.2 Sideward Shuffle",
        //        Description: "Sideward Shuffle",
        //        Group: "Structural Integrity"
        //    },
        //    {
        //        DisplayName: "3.2 Burpies",
        //        Description: "Burpies",
        //        Group: "Structural Integrity"
        //    },
        //    //{
        //    //    DisplayName: "Other",
        //    //    Description: "Other",
        //    //    Group: "Structural Integrity"
        //    //},
        //    {
        //        DisplayName: "1.6 & 5.5 Wheel Barrow",
        //        Description: "Wheel Barrow",
        //        Group: "Coordination and Balance"
        //    },
        //    {
        //        DisplayName: "1.4 Dribble Ball",
        //        Description: "Dribble Ball",
        //        Group: "Coordination and Balance"
        //    },
        //    {
        //        DisplayName: "1.4 Paddle Ball while walking",
        //        Description: "Paddle Ball while walking",
        //        Group: "Coordination and Balance"
        //    },
        //    {
        //        DisplayName: "1.9 Backward Roll",
        //        Description: "Backward Roll",
        //        Group: "Coordination and Balance"
        //    },
        //    {
        //        DisplayName: "1.9 Forward Roll",
        //        Description: "Forward Roll",
        //        Group: "Coordination and Balance"
        //    },
        //    {
        //        DisplayName: "1.4 Rebounding Med Ball Throw into wall",
        //        Description: "Rebounding Med Ball Throw into wall",
        //        Group: "Coordination and Balance"
        //    },
        //    {
        //        DisplayName: "1.8 & 1.9 Overhand Ball Throw and Catch",
        //        Description: "Overhand Ball Throw and Catch",
        //        Group: "Coordination and Balance"
        //    },
        //    {
        //        DisplayName: "1.6 Handstand",
        //        Description: "Handstand",
        //        Group: "Coordination and Balance"
        //    },
        //    {
        //        DisplayName: "1.1 Vert Jump and Roll",
        //        Description: "Vert Jump and Roll",
        //        Group: "Coordination and Balance"
        //    },
        //    {
        //        DisplayName: "1.8 & 1.9 Throw Roll and Catch",
        //        Description: "Throw Roll and Catch",
        //        Group: "Coordination and Balance"
        //    },

        //    {
        //        DisplayName: "1.3 Sprinting",
        //        Description: "Sprinting",
        //        Group: "Areobic Endurance"
        //    },
        //    {
        //        DisplayName: "1.3 & 2.4 Jogging",
        //        Description: "Jogging",
        //        Group: "Areobic Endurance"
        //    },
        //    {
        //        DisplayName: "3.2 Shadow Boxing",
        //        Description: "Shadow Boxing",
        //        Group: "Areobic Endurance"
        //    },
        //    {
        //        DisplayName: "3.7 Wrestling",
        //        Description: "Wrestling",
        //        Group: "Areobic Endurance"
        //    },
        //    {
        //        DisplayName: "1.6 & 1.9 60 Vertical Jumps In as short as time as possible",
        //        Description: "60 Vertical Jumps In as short as time as possible",
        //        Group: "Areobic Endurance"
        //    },
        //    {
        //        DisplayName: "1.3 Walk 10 Yards, Jog 10 Yards, Sprint 10 Yards - repeat",
        //        Description: "Walk 10 Yards, Jog 10 Yards, Sprint 10 Yards - repeat",
        //        Group: "Areobic Endurance"
        //    },
        //    {
        //        DisplayName: "1.4 Pro Agility Shuttle",
        //        Description: "Pro Agility Shuttle",
        //        Group: "Areobic Endurance"
        //    },
        //    {
        //        DisplayName: "1.4 Back Pedal Sprints",
        //        Description: "Back Pedal Sprints",
        //        Group: "Areobic Endurance"
        //    },
        //    {
        //        DisplayName: "Write your own",
        //        Description: "Other",
        //        Group: "Areobic Endurance"
        //    }
        //];


        var _orgId = $scope.viewAddUpdateModel.OrgId;

        var setCurrentPBActivity = function (pBActivityId) {
            if (!pBActivityId)
                $scope.currentActivity = '';
            $scope.currentActivity = $scope.pBActivityList.filter(function (item) {
                return item.PBActivityId == pBActivityId;
            })[0];
        }

        $scope._currentPBActivityChange = function (pBActivityId) {
            setCurrentPBActivity(pBActivityId);
            $scope.viewAddUpdateModel.MeasuredValue1 = '';
            $scope.viewAddUpdateModel.MeasuredValue2 = '';
            $scope.viewAddUpdateModel.MeasuredValue3 = '';
        };

        $scope._orgChange = function (orgId, reloadMbGrid, loadPbMbActivity) {

            if (reloadMbGrid) {
                $scope._listActivity = [];
                getActivityList();
            }

            $scope.viewAddUpdateModel.OrgId = orgId;

            if (loadPbMbActivity) {
                getPBActivityList();
                $scope.viewAddUpdateModel.PBActivityId = '';
                $scope.viewAddUpdateModel.MeasuredValue1 = '';
                $scope.viewAddUpdateModel.MeasuredValue2 = '';
                $scope.viewAddUpdateModel.MeasuredValue3 = '';
                $scope.viewAddUpdateModel.Description = '';
                $scope.viewAddUpdateModel.MeasurementRep = '';
            }
        }
    };

})(angular.module('MobileViewModule'));

