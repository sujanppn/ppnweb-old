
(function (module) {

    module.controller('ActivityLogEntryCtrl', ActivityLogEntryCtrl);

    ActivityLogEntryCtrl.$inject = ['$scope', 'API', '$compile', '$location', 'localStorageService'];

    function ActivityLogEntryCtrl($scope, API, $compile, $location, localStorageService) {

        window.document.title = "Activity Log";
        $scope.viewListModel = {
            OrganizationList: []
           // ActivityList:[],
        };

        $scope.pBActivityList = [];
        $scope.currentActivity = {};

        $scope.viewModel = {
            SelectedOrgId: 0,
            Description: '',
        };

       
        //var OrgId = $scope.viewAddUpdateModel.OrgId;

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
            PBActivityId:0,
            MeasuredValue1:'',
            MeasuredValue2:'',
            MeasuredValue3:'',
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

        $scope.reloadGridActivityEntries = function () {
            var grid = $("#activityLogGrid").data("kendoGrid");
            grid.dataSource.page(1);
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
                    }
                   getPBActivityList();
                    
                }
            });
        };
        getOrgList();

        //Player activity Log Allowed
        function getPBActivityList() {
            $scope.pBActivityList = [];
            if (!$scope.viewModel.SelectedOrgId)
                return;
            var url = "/activitybuilder/PlayerActivityLogAllowedGet/" + $scope.viewAddUpdateModel.OrgId;
            API.get(url, { ShowLoader: true }).then(function (data) {
                data = data.Data;
                if (data) {
                    $scope.pBActivityList = data;

                    //for dropdown in kendo
                    $("#pBActivityIdDDL").data("kendoDropDownList").dataSource.read();
                }
                //if (!data || data.length == 0)
                //if ($scope.viewModel.SelectedOrgId != $scope.viewAddUpdateModel.OrgId) {
                //    $scope.viewAddUpdateModel.PBActivityId = '';
                //}
            });
        }

        $scope._openAddUpdateSlider = function (viewModel) {
            if (!$scope.viewListModel.OrganizationList.length) {
                return;
            }
            initViewAddUpdateModel();
            $scope.viewAddUpdateModel.OrgId = viewModel.SelectedOrgId;
            // getPBActivityList();
            //$scope._orgChange($scope.viewAddUpdateModel.OrgId);
            global.slideModalShow('#LogEntryAddUpdateSlider', '.page-header', 'S');
        };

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
            //angular.copy($scope.viewAddUpdateModel, model);

            //if ($scope.showActivityDescriptionTextBox) {
            //    model.Description = $scope._activityDescriptionText.Value;
            //}

            if (_isParent)
                model.UserId = _selectedChildUserId;

            API.post('/activitybuilder/PlayerDailyActivityLogUpdate', model).then(function (data) {
                initViewAddUpdateModel();
                $scope.reloadGridActivityEntries();
                $scope.LogEntryAddUpdateSliderCloseBtn();
            });
        };

        $scope._updateActivityLogEntryes = function (item) {
         /* $scope.viewAddUpdateModel.OrgId = item.OrgId;
            $scope.viewAddUpdateModel.Id = item.Id;
            $scope.viewAddUpdateModel.Description = item.Description;
            $scope.viewAddUpdateModel.MeasurementRep = item.MeasurementRep;
            $scope.viewAddUpdateModel.PBActivityId = item.PBActivityId;
            $scope.viewAddUpdateModel.MeasuredValue1 = item.MeasuredValue1;
            $scope.viewAddUpdateModel.MeasuredValue2 = item.MeasuredValue2;
            $scope.viewAddUpdateModel.MeasuredValue3 = item.MeasuredValue3;
            $scope.viewAddUpdateModel.Date = item.Date;*/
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
            global.slideModalShow('#LogEntryAddUpdateSlider', '.page-header', 'S');
            //getPBActivityList();
        };

        $scope._deletActivityLogEntryes = function (item) {
            if (confirm('Are you sure want to delete?')) {
                var url = '/activitybuilder/PlayerDailyActivityLogDelete/' + item.Id;

                if (_isParent)
                    url = '/activitybuilder/PlayerDailyActivityLogDelete/' + item.Id+'/'+_selectedChildUserId;

                API.delete(url).then(function (data) {
                    $scope.reloadGridActivityEntries();
                });
            }
        };

        $scope.LogEntryAddUpdateSliderCompExp = function () {
            global.slideModalMinMax('#LogEntryAddUpdateSlider', '.page-header', 'S');
        };

        $scope.LogEntryAddUpdateSliderCloseBtn = function () {

            if ($scope.viewModel.SelectedOrgId != $scope.viewAddUpdateModel.OrgId) {
                $scope.viewAddUpdateModel.OrgId = $scope.viewModel.SelectedOrgId;
                getPBActivityList();
            }

            global.slideModalShow('#LogEntryAddUpdateSlider', '.page-header', 'S');
        };

        setTimeout(function () {
            $scope.activityLogGridOptions = {
                dataSource: {
                    schema: {
                        data: function (data) {
                            return data["DailyActivityLog"] || [];
                        },
                        total: function (data) {
                            if (data && data.Pagination) {
                                return data["Pagination"].TotalRecords || 0;
                            } else {
                                return 0;
                            }
                        }
                    },
                    transport: {
                        read: function (e) {
                            var dir = "asc";
                            var field = "";
                            if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                field = e.data.sort[0].field;
                                dir = e.data.sort[0].dir;
                            }
                            $scope.filterOptions = {
                                PageNumber: e.data.page,
                                PageSize: e.data.pageSize,
                                OrgId: $scope.viewModel.SelectedOrgId,
                                Description: $scope.viewModel.Description,
                                UserId: 0,
                            };
                            if (_isParent)
                                $scope.filterOptions.UserId = _selectedChildUserId;

                            API.getWithParams('/activitybuilder/PlayerDailyActivityLogGet', $scope.filterOptions, true).then(function (data) {
                                if (data !== undefined && data !== null) {

                                  e.success(data["Data"]);
                                }
                                else {
                                    e.success({ "Pagination": { TotalRecords: 0 }, "DailyActivityLog": [] });
                                }
                            }, function (err) {
                                console.log(err);
                                e.success({ "Pagination": { TotalRecords: 0 }, "DailyActivityLog": [] });
                            });
                        }
                    },
                    pageSize: 25,
                    serverPaging: true,
                    serverSorting: false
                },
                rowTemplate: kendo.template($("#activityLogGridTemplate").html()),
                sortable: true,
                pageable: {
                    pageSize: 25,
                    pageSizes: [25, 50, 75, 100],
                    refresh: true,
                    messages: {
                        itemsPerPage: ""
                    }
                },
                columns: [
                      {
                          title: "Organization",
                          field: "OrganizationName",
                          width: 100
                      },
                 {
                     title: "Activity Description",
                     field: "Description",
                     width: 180
                 },
                 {
                     title: "Duration/Measurement/Repetition",
                     field: "MeasurementRep",
                     width: 120
                 },

                  {
                      title: "Date",
                      field: "Date",
                      width: 50
                  },
                   {
                       title: "",
                       field: "",
                       width: 100
                   },
                ]
            };
        }, 500);


        //Activity description dropdown group
        //$scope._activityDescription = "";
        /*
        $scope.activityDescriptionJson = [
            {
                DisplayName: "1.3 Skipping With Arm Circle",
                Description: "Skipping With Arm Circle",
                Group: "Dynamic Warm Ups"
            },
            {
                DisplayName: "1.3 Skipping with Arm Flaps",
                Description: "Skipping with Arm Flaps",
                Group: "Dynamic Warm Ups"
            },
            {
                DisplayName: "1.3 Skipping Backwards with Backward Arm Circles",
                Description: "Skipping Backwards with Backward Arm Circles",
                Group: "Dynamic Warm Ups"
            },
            {
                DisplayName: "1.6 Jumping Jacks",
                Description: "Jumping Jacks",
                Group: "Dynamic Warm Ups"
            },
            {
                DisplayName: "1.4 & 3.3 Walking Lunges Forward",
                Description: "Walking Lunges Forward",
                Group: "Dynamic Warm Ups"
            },
            {
                DisplayName: "1.4 & 3.3 Walking Lunges Backwards",
                Description: "Walking Lunges Backwards",
                Group: "Dynamic Warm Ups"
            },
            {
                DisplayName: "3.6 Toe Touches",
                Description: "Toe Touches",
                Group: "Dynamic Warm Ups"
            },
            {
                DisplayName: "1.3 Butt Kicks",
                Description: "Butt Kicks",
                Group: "Dynamic Warm Ups"
            },
            {
                DisplayName: "1.3 High Knees In Place",
                Description: "High Knees In Place",
                Group: "Dynamic Warm Ups"
            },
            {
                DisplayName: "1.3 High Knees Lateral",
                Description: "High Knees Lateral",
                Group: "Dynamic Warm Ups"
            },
            {
                DisplayName: "3.7 Run In Place",
                Description: "Run In Place",
                Group: "Dynamic Warm Ups"
            },
            //{
            //    DisplayName: "Other",
            //    Description: "Other",
            //    Group: "Dynamic Warm Ups"
            //},
            {
                DisplayName: "4.1 Calf Raises",
                Description: "Calf Raises",
                Group: "Flexibility"
            },
            {
                DisplayName: "4.1 Arms Over Head Stretch To Each Side",
                Description: "Arms Over Head Stretch To Each Side",
                Group: "Flexibility"
            },
            {
                DisplayName: "3.6 Standing Feet Together Touch Toes",
                Description: "Standing Feet Together Touch Toes",
                Group: "Flexibility"
            },
            {
                DisplayName: "4.1 Yoga- Various",
                Description: "Yoga- Various",
                Group: "Flexibility"
            },
            {
                DisplayName: "1.7 Planks",
                Description: "Planks",
                Group: "Flexibility"
            },
            {
                DisplayName: "3.5 Straddle Stretch",
                Description: "Straddle Stretch",
                Group: "Flexibility"
            },
            {
                DisplayName: "3.6 Seated Toe Touch",
                Description: "Seated Toe Touch",
                Group: "Flexibility"
            },
            {
                DisplayName: "2.1 Trunk and Hip Flexion Large Body Circles",
                Description: "Trunk and Hip Flexion Large Body Circles",
                Group: "Flexibility"
            },
            {
                DisplayName: "3.6 & 5.5 Partner Stretch",
                Description: "Partner Stretch",
                Group: "Flexibility"
            },
            {
                DisplayName: "2.1 & 3.5 Flex To Opposite Leg",
                Description: "Flex To Opposite Leg",
                Group: "Flexibility"
            },
            {
                DisplayName: "3.6 Sea Lion Stretch",
                Description: "Sea Lion Stretch",
                Group: "Flexibility"
            },
            //{
            //    DisplayName: "Other",
            //    Description: "Other",
            //    Group: "Flexibility"
            //},
            {
                DisplayName: "1.3 Box Jumps",
                Description: "Box Jumps",
                Group: "Structural Integrity"
            },
            {
                DisplayName: "1.8 Single Leg Jumps",
                Description: "Single Leg Jumps",
                Group: "Structural Integrity"
            },
            {
                DisplayName: "1.5 Broad Jumps",
                Description: "Broad Jumps",
                Group: "Structural Integrity"
            },
            {
                DisplayName: "1.9 Vertical Jumps",
                Description: "Vertical Jumps",
                Group: "Structural Integrity"
            },
            {
                DisplayName: "3.3 Push Ups",
                Description: "Push Ups",
                Group: "Structural Integrity"
            },
            {
                DisplayName: "3.3 & 3.4 Sit Ups",
                Description: "Sit Ups",
                Group: "Structural Integrity"
            },
            {
                DisplayName: "1.3 Back Pedal",
                Description: "Back Pedal",
                Group: "Structural Integrity"
            },
            {
                DisplayName: "1.2 Sideward Shuffle",
                Description: "Sideward Shuffle",
                Group: "Structural Integrity"
            },
            {
                DisplayName: "3.2 Burpies",
                Description: "Burpies",
                Group: "Structural Integrity"
            },
            //{
            //    DisplayName: "Other",
            //    Description: "Other",
            //    Group: "Structural Integrity"
            //},
            {
                DisplayName: "1.6 & 5.5 Wheel Barrow",
                Description: "Wheel Barrow",
                Group: "Coordination and Balance"
            },
            {
                DisplayName: "1.4 Dribble Ball",
                Description: "Dribble Ball",
                Group: "Coordination and Balance"
            },
            {
                DisplayName: "1.4 Paddle Ball while walking",
                Description: "Paddle Ball while walking",
                Group: "Coordination and Balance"
            },
            {
                DisplayName: "1.9 Backward Roll",
                Description: "Backward Roll",
                Group: "Coordination and Balance"
            },
            {
                DisplayName: "1.9 Forward Roll",
                Description: "Forward Roll",
                Group: "Coordination and Balance"
            },
            {
                DisplayName: "1.4 Rebounding Med Ball Throw into wall",
                Description: "Rebounding Med Ball Throw into wall",
                Group: "Coordination and Balance"
            },
            {
                DisplayName: "1.8 & 1.9 Overhand Ball Throw and Catch",
                Description: "Overhand Ball Throw and Catch",
                Group: "Coordination and Balance"
            },
            {
                DisplayName: "1.6 Handstand",
                Description: "Handstand",
                Group: "Coordination and Balance"
            },
            {
                DisplayName: "1.1 Vert Jump and Roll",
                Description: "Vert Jump and Roll",
                Group: "Coordination and Balance"
            },
            {
                DisplayName: "1.8 & 1.9 Throw Roll and Catch",
                Description: "Throw Roll and Catch",
                Group: "Coordination and Balance"
            },
            //{
            //    DisplayName: "Other",
            //    Description: "Other",
            //    Group: "Coordination and Balance"
            //},
            {
                DisplayName: "1.3 Sprinting",
                Description: "Sprinting",
                Group: "Areobic Endurance"
            },
            {
                DisplayName: "1.3 & 2.4 Jogging",
                Description: "Jogging",
                Group: "Areobic Endurance"
            },
            {
                DisplayName: "3.2 Shadow Boxing",
                Description: "Shadow Boxing",
                Group: "Areobic Endurance"
            },
            {
                DisplayName: "3.7 Wrestling",
                Description: "Wrestling",
                Group: "Areobic Endurance"
            },
            {
                DisplayName: "1.6 & 1.9 60 Vertical Jumps In as short as time as possible",
                Description: "60 Vertical Jumps In as short as time as possible",
                Group: "Areobic Endurance"
            },
            {
                DisplayName: "1.3 Walk 10 Yards, Jog 10 Yards, Sprint 10 Yards - repeat",
                Description: "Walk 10 Yards, Jog 10 Yards, Sprint 10 Yards - repeat",
                Group: "Areobic Endurance"
            },
            {
                DisplayName: "1.4 Pro Agility Shuttle",
                Description: "Pro Agility Shuttle",
                Group: "Areobic Endurance"
            },
            {
                DisplayName: "1.4 Back Pedal Sprints",
                Description: "Back Pedal Sprints",
                Group: "Areobic Endurance"
            },
            {
                DisplayName: "Write your own",
                Description: "Other",
                Group: "Areobic Endurance"
            }
        ];
        
        $scope.activityDesc_kOptions = {
            filter: "contains",
            dataTextField: "DisplayName",
            dataValueField: "Description",
            dataSource: {
                transport: {
                    read: function (e) {
                        $scope.activityDescriptionJson.sort(function (a, b) {
                            if (a.Description < b.Description) return -1;
                            if (a.Description > b.Description) return 1;
                            return 0;
                        });

                        var len = $scope.activityDescriptionJson.length;

                        for (var i = 0; i < len; i++) {

                            if ($scope.activityDescriptionJson[i].Description === 'Other') {
                                $scope.activityDescriptionJson[i].DisplayOrder = 0;
                            }
                            else {
                                $scope.activityDescriptionJson[i].DisplayOrder = i + 1;
                            }
                        }

                        e.success($scope.activityDescriptionJson);
                    }
                },
                group: { field: "Group" },
                sort: { field: "DisplayOrder", dir: "asc" }
            },
            change: function (e) {

            }
        };

        */
        // for  orgactivitykoption
        $scope.orgactivity_kOptions = {
            filter: "contains",
            dataTextField: "ActivityName",
            dataValueField: "PBActivityId",
            dataSource: {
                transport: {
                    read: function (e) {
                        e.success($scope.pBActivityList);
                    }
                },
                sort: { field: "ActivityName", dir: "asc" }
            },
            change: function (e) {

            }
        };

        var _orgId = $scope.viewAddUpdateModel.OrgId;

       // $scope._activityDescriptionText = { Value: "" };
      //  $scope.showActivityDescriptionTextBox = false;
        //$scope._showActivityDropdown = false;
       /* $scope.onOtherClick = function (val) {
            $scope._activityDescriptionText.Value = "";
            if (val === "Other") {
                $scope.showActivityDescriptionTextBox = true;
            }
            else {
                $scope.showActivityDescriptionTextBox = false;
            }
        }*/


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

        

        $scope._orgChange = function (orgId, reloadGrid, loadPbActivity) {

            $scope.viewAddUpdateModel.OrgId = orgId;
           // $scope.viewAddUpdateModel.OrgId = orgId;
           // $scope.viewModel.SelectedOrgId=
          //  $scope.viewModel.SelectedOrgId = orgId
           /* var excelOrgIds = [1263, 1268, 1269, 1330, 19];
            //19 = Org-demo22 => live

            if (location.host === "dev.ppnsports.com") {
                excelOrgIds = [15, 19];
                // Radiant 102, radiant_1511
            }
            else if (location.host.indexOf("localhost") > -1) {
                excelOrgIds = [2, 19];
                //6 tools university
            }*/

         //   orgId = orgId ? parseInt(orgId) : "";

          //  $scope._activityDescriptionText.Value = "";
           // $scope.showActivityDescriptionTextBox = false;
            
           /* if (excelOrgIds.indexOf(orgId) > -1) {
                $scope._showActivityDropdown = true;
                if (editMode) {
                    var checkIfOther = global.getMatchedPropertyByProperty($scope.activityDescriptionJson, "Description", $scope.viewAddUpdateModel.Description);
                    if (checkIfOther === null) {
                        $scope.showActivityDescriptionTextBox = true;
                        $scope._activityDescriptionText.Value = $scope.viewAddUpdateModel.Description;
                        $scope.viewAddUpdateModel.Description = "";
                    }
                }
                else {
                    $scope.viewAddUpdateModel.Description = "";
                }

            }
            else {
                $scope._showActivityDropdown = false;
            }*/
            if (loadPbActivity)
            {
                getPBActivityList();
                $scope.viewAddUpdateModel.PBActivityId = '';
                $scope.viewAddUpdateModel.MeasuredValue1 = '';
                $scope.viewAddUpdateModel.MeasuredValue2 = '';
                $scope.viewAddUpdateModel.MeasuredValue3 = '';
                $scope.viewAddUpdateModel.Description = '';
                $scope.viewAddUpdateModel.MeasurementRep = '';
            }
          
            if (reloadGrid)
            {
               $scope.reloadGridActivityEntries();
            }
        }

    };

})(angular.module('PlayerModuleSPA'));
