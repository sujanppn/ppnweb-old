(function (module) {
    module.controller('MvActivityEntryCtrl', ['$scope', 'API',
        function ($scope, API) {

            $scope._setHeaderProgramType = 'Activity Log';

            $scope.userType = window.GlbUserType ? window.GlbUserType.toLowerCase() : "";
            $scope.isCoachAdmin = false;
            $scope.isCoachExecutive = false;
            $scope.isCoach = false;
            $scope.isPlayer = false;

            if ($scope.userType === 'coach' || $scope.userType === 'Coach') {
                $scope.isCoach = true;
                if (GlbCoachRole && GlbCoachRole === 'Org_Admin') {
                    $scope.isCoachAdmin = true;
                }
                if (GlbCoachRole && GlbCoachRole === 'Org_Executive') {
                    $scope.isCoachExecutive = true;
                }
            }
            if ($scope.userType === 'player' || $scope.userType === 'Player') {
                $scope.isPlayer = true;
            }
            $scope._userTimeZoneOffSet = GlbUserTimeZoneOffSet;
            var _orgId = 0;
            if (window.GlbOrganizationId && window.GlbOrganizationId !== '0') {
                _orgId = window.GlbOrganizationId;
            } else {
                //for browser ..
                if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                    _orgId = localStorage['_OrgId'];
                }
            }
            //------------------------------------------------------------------------------//

            $scope.viewListModel = {
                OrganizationList: [],
                ListOfActivityesLogs: [],
            };
            $scope.viewAddUpdateModel = {
                Description: '',
                MeasurementRep: '',
                Date: '',
                OrgId: '',
                Id: ''
            };
            $scope.viewModel = {};

            $scope._activityDescriptionText = { Value: "" };
            $scope.showActivityDescriptionTextBox = false;
            $scope._showActivityDropdown = false;


            //Activity description dropdown group
            $scope._activityDescription = "";

            $scope.activityDescriptionJson = [
                {
                    Description: "Skipping With Arm Circle",
                    Group: "Dynamic Warm Ups"
                },
                {
                    Description: "Skipping with Arm Flaps",
                    Group: "Dynamic Warm Ups"
                },
                {
                    Description: "Skipping Backwards with Backward Arm Circles",
                    Group: "Dynamic Warm Ups"
                },
                {
                    Description: "Jumping Jacks",
                    Group: "Dynamic Warm Ups"
                },
                {
                    Description: "Walking Lunges Forward",
                    Group: "Dynamic Warm Ups"
                },
                {
                    Description: "Walking Lunges Backwards",
                    Group: "Dynamic Warm Ups"
                },
                {
                    Description: "Toe Touches",
                    Group: "Dynamic Warm Ups"
                },
                {
                    Description: "Butt Kicks",
                    Group: "Dynamic Warm Ups"
                },
                {
                    Description: "High Knees In Place",
                    Group: "Dynamic Warm Ups"
                },
                {
                    Description: "High Knees Lateral",
                    Group: "Dynamic Warm Ups"
                },
                {
                    Description: "Run In Place",
                    Group: "Dynamic Warm Ups"
                },
                {
                    Description: "Other",
                    Group: "Dynamic Warm Ups"
                },
                {
                    Description: "Calf Raises",
                    Group: "Flexibility"
                },
                {
                    Description: "Arms Over Head Stretch To Each Side",
                    Group: "Flexibility"
                },
                {
                    Description: "Standing Feet Together Touch Toes",
                    Group: "Flexibility"
                },
                {
                    Description: "Yoga- Various",
                    Group: "Flexibility"
                },
                {
                    Description: "Planks",
                    Group: "Flexibility"
                },
                {
                    Description: "Straddle Stretch",
                    Group: "Flexibility"
                },
                {
                    Description: "Seated Toe Touch",
                    Group: "Flexibility"
                },
                {
                    Description: "Trunk and Hip Flexion Large Body Circles",
                    Group: "Flexibility"
                },
                {
                    Description: "Partner Stretch",
                    Group: "Flexibility"
                },
                {
                    Description: "Flex To Opposite Leg",
                    Group: "Flexibility"
                },
                {
                    Description: "Sea Lion Stretch",
                    Group: "Flexibility"
                },
                {
                    Description: "Other",
                    Group: "Flexibility"
                },
                {
                    Description: "Box Jumps",
                    Group: "Structural Integrity"
                },
                {
                    Description: "Single Leg Jumps",
                    Group: "Structural Integrity"
                },
                {
                    Description: "Broad Jumps",
                    Group: "Structural Integrity"
                },
                {
                    Description: "Vertical Jumps",
                    Group: "Structural Integrity"
                },
                {
                    Description: "Push Ups",
                    Group: "Structural Integrity"
                },
                {
                    Description: "Sit Ups",
                    Group: "Structural Integrity"
                },
                {
                    Description: "Back Pedal",
                    Group: "Structural Integrity"
                },
                {
                    Description: "Sideward Shuffle",
                    Group: "Structural Integrity"
                },
                {
                    Description: "Burpies",
                    Group: "Structural Integrity"
                },
                {
                    Description: "Other",
                    Group: "Structural Integrity"
                },
                {
                    Description: "Wheel Barrow",
                    Group: "Coordination and Balance"
                },
                {
                    Description: "Dribble Ball",
                    Group: "Coordination and Balance"
                },
                {
                    Description: "Paddle Ball while walking",
                    Group: "Coordination and Balance"
                },
                {
                    Description: "Backward Roll",
                    Group: "Coordination and Balance"
                },
                {
                    Description: "Forward Roll",
                    Group: "Coordination and Balance"
                },
                {
                    Description: "Rebounding Med Ball Throw into wall",
                    Group: "Coordination and Balance"
                },
                {
                    Description: "Overhand Ball Throw and Catch",
                    Group: "Coordination and Balance"
                },
                {
                    Description: "Handstand",
                    Group: "Coordination and Balance"
                },
                {
                    Description: "Vert Jump and Roll",
                    Group: "Coordination and Balance"
                },
                {
                    Description: "Throw Roll and Catch",
                    Group: "Coordination and Balance"
                },
                {
                    Description: "Other",
                    Group: "Coordination and Balance"
                },
                {
                    Description: "Sprinting",
                    Group: "Areobic Endurance"
                },
                {
                    Description: "Jogging",
                    Group: "Areobic Endurance"
                },
                {
                    Description: "Shadow Boxing",
                    Group: "Areobic Endurance"
                },
                {
                    Description: "Wrestling",
                    Group: "Areobic Endurance"
                },
                {
                    Description: "60 Vertical Jumps In as short as time as possible",
                    Group: "Areobic Endurance"
                },
                {
                    Description: "Walk 10 Yards, Jog 10 Yards, Sprint 10 Yards - repeat",
                    Group: "Areobic Endurance"
                },
                {
                    Description: "Pro Agility Shuttle",
                    Group: "Areobic Endurance"
                },
                {
                    Description: "Back Pedal Sprints",
                    Group: "Areobic Endurance"
                },
                {
                    Description: "Other",
                    Group: "Areobic Endurance"
                }
            ];

            $scope.viewAddUpdateModel.Date = moment.utc(new Date()).format('MM/DD/YYYY');
            $scope.$watch('activityLogDate', function (oldVal, newVal) {
            });

            $scope.currentPaginationData = {};

            var getListOfActivityLoged = function (pageNumber, pageSize) {

                var filterOptions = {
                    PageNumber: pageNumber,
                    PageSize: 10,
                    OrgId: $scope.viewModel.SelectedOrgId,
                    Description: $scope.viewModel.Description
                };
                API.getWithParams('/activitybuilder/PlayerDailyActivityLogGet', filterOptions, { ShowLoader: true }).then(function (data) {

                    if (data && data.Data && data.Data.DailyActivityLog) {
                        angular.forEach(data.Data.DailyActivityLog, function (item, key) {
                            var data = global.getMatchedPropertyByProperty($scope.viewListModel.ListOfActivityesLogs, 'Id', item.Id, null);
                            if (data === null) {
                                $scope.viewListModel.ListOfActivityesLogs.push(item);
                            }
                        })
                        $scope.currentPaginationData = data.Data.Pagination;
                        if ($scope.currentPaginationData.PageNumber === 1) {
                            $scope.isPrev = false;
                            $scope.isNext = true;
                        } else {
                            $scope.isPrev = true;
                            if ($scope.currentPaginationData.PageNumber === $scope.currentPaginationData.TotalPages) {
                                $scope.isNext = false;
                            } else {
                                $scope.isNext = true;
                            }
                        }
                    }
                }, function (err) {
                    $scope.viewListModel.ListOfActivityesLogs = [];
                });
            };

            $scope.showMore = function () {
                $scope.viewModel.currentPageNumber++;
                if ($scope.viewModel.currentPageNumber <= $scope.currentPaginationData.TotalPages) {
                    getListOfActivityLoged($scope.viewModel.currentPageNumber, $scope.viewModel.currentpageSize);
                }
            };

            var getOrgList = function () {
                API.get("/Profile/PlayerOrganizationsGet", { ShowLoader: true }).then(function (data) {
                    if (data && data['Data']) {
                        $scope.viewListModel.OrganizationList = data['Data'];
                        $scope.viewModel.SelectedOrgId = $scope.viewListModel.OrganizationList[0].OrganizationId;
                        $scope.viewAddUpdateModel.OrgId = $scope.viewListModel.OrganizationList[0].OrganizationId;
                        $scope.viewModel.currentPageNumber = 1;
                        $scope.viewModel.currentpageSize = 5;
                        getListOfActivityLoged($scope.viewModel.currentPageNumber, $scope.viewModel.currentpageSize);
                    }
                });
            }; getOrgList();

            $scope.reloadGridActivityEntries = function () {
                $scope.viewListModel.ListOfActivityesLogs = [];
                $scope.viewModel.currentPageNumber = 1;
                getListOfActivityLoged($scope.viewModel.currentPageNumber, $scope.viewModel.currentpageSize);
            };

            $scope.openAddSliderActivity = function () {
                initViewAddUpdateModel();
                $scope._orgChange($scope.viewAddUpdateModel.OrgId);
                initSlider.callSlider('#activityAddLog');
            };

            $scope.onOtherClick = function (val) {
                $scope._activityDescriptionText.Value = "";
                if (val === "Other") {
                    $scope.showActivityDescriptionTextBox = true;
                }
                else {
                    $scope.showActivityDescriptionTextBox = false;
                }
            }

            $scope._orgChange = function (orgId, editMode) {
                var excelOrgIds = [1263, 1268, 1269, 1330, 19, 2];
                //19 = Org-demo22 => live

                if (location.host === "dev.ppnsports.com") {
                    excelOrgIds = [15, 19];
                    // Radiant 102, radiant_1511
                }
                else if (location.host.indexOf("localhost") > -1) {
                    excelOrgIds = [2];
                    //6 tools university
                } else {
                    excelOrgIds = [2];
                }

                orgId = orgId ? parseInt(orgId) : "";

                $scope._activityDescriptionText.Value = "";
                $scope.showActivityDescriptionTextBox = false;
                if (editMode) {
                    var checkIfOther = global.getMatchedPropertyByProperty($scope.activityDescriptionJson, "Description", $scope.viewAddUpdateModel.Description);
                    if (checkIfOther === null) {
                        $scope._activityDescriptionText.Value = $scope.viewAddUpdateModel.Description;
                    } else {
                        $scope.showActivityDescriptionTextBox = false;
                        $scope._activityDescriptionText.Value = '';
                    }
                }
                else {
                    $scope.viewAddUpdateModel.Description = "";
                }
                if (excelOrgIds.indexOf(orgId) > -1) {
                    $scope._showActivityDropdown = true;
                }
                else {
                    $scope._showActivityDropdown = false;
                }
            }
            var initViewAddUpdateModel = function () {
                $scope.viewAddUpdateModel = {
                    Id: '',
                    OrgId: $scope.viewListModel.OrganizationList[0].OrganizationId,
                    Description: '',
                    MeasurementRep: '',
                    Date: moment(new Date()).format("MM/DD/YYYY")
                };
            };
            $scope.addUpdateActivityLogEntry = function () {
                var model = {};
                model.Id = $scope.viewAddUpdateModel.Id;
                model.OrgId = $scope.viewAddUpdateModel.OrgId;
                model.Date = $scope.viewAddUpdateModel.Date;
                model.Description = $scope.viewAddUpdateModel.Description;
                model.MeasurementRep = $scope.viewAddUpdateModel.MeasurementRep;
                if ($scope.showActivityDescriptionTextBox) {
                    model.Description = $scope._activityDescriptionText.Value;
                }
                API.post('/activitybuilder/PlayerDailyActivityLogUpdate', model).then(function (data) {
                    $scope.viewListModel.ListOfActivityesLogs = [];
                    $scope.viewModel.currentPageNumber = 1;
                    getListOfActivityLoged($scope.viewModel.currentPageNumber, $scope.viewModel.currentpageSize);
                    initViewAddUpdateModel();
                    initSlider.closeSlider();
                });
            };
            $scope._updateActivityLogEntryes = function (item) {
                angular.copy(item, $scope.viewAddUpdateModel);
                $scope.viewAddUpdateModel.Date = moment($scope.viewAddUpdateModel.Date).format('MM/DD/YYYY');
                $scope._orgChange(item.OrgId, true);
                initSlider.callSlider('#activityAddLog');
            };

            $scope._deletActivityLogEntryesOk = function (id) {
                $('#confirmAlertModal').modal('hide');
                API.delete('/activitybuilder/PlayerDailyActivityLogDelete/' + id).then(function (data) {
                    //$scope.viewListModel.ListOfActivityesLogs = [];
                    //$scope.viewModel.currentPageNumber = 1;
                    for (var i = 0; i < $scope.viewListModel.ListOfActivityesLogs.length; i++) {
                        if ($scope.viewListModel.ListOfActivityesLogs[i].Id == item.Id)
                            $scope.viewListModel.ListOfActivityesLogs.splice(i);
                    }
                    getListOfActivityLoged($scope.viewModel.currentPageNumber, $scope.viewModel.currentpageSize);
                });

            };


            $scope._deletActivityLogEntryes = function (item) {

                var confirmMsg = "Are you sure want to delete?";
                var signUpCancelBtnHtml = "";

                signUpCancelBtnHtml = '<span class="custom-action-btn btn-ok"';
                signUpCancelBtnHtml += "ng-click=joinEventOk(" + "'" + item.Id + "'" + ")";
                signUpCancelBtnHtml += ">Delete</span>";

                $("#messageBodyId").html("").append(confirmMsg);
                $("#saveBtnAppend").html("").append(signUpCancelBtnHtml);
                $compile($("#confirmAlertModal").contents())($scope);
                $('#confirmAlertModal').modal('show');
            };


            $scope.goToNetiveApp = function () {
                //call function here netive ..
                try {
                    PPN.exitReportDetail();
                } catch (e) {

                }

                try {
                    var obj = {
                        FunctionName: "ExitActivityEntry",
                        EventMetaId: "",
                        EventTitle: "",
                        SurveyId: ""
                    };
                    PPN.exitWebView(JSON.stringify(obj));
                } catch (e) {

                }
            };

        }]);

})(angular.module('MobileViewModule'));