
(function () {

    angular.module('PlayerModuleSPA')
    .controller('GoalMgmtCtrl', ['$scope', 'API', '$compile', 'dialogService', '$window', 'localStorageService', '$filter', function ($scope, API, $compile, dialogService, $window, localStorageService, $filter) {

        $window.document.title = "BHAG & Goals";
        var _userId = localStorage._UserId;
        $scope.activityList = [];
        $scope.catagoryList = [];
        $scope.goalList = [];
        $scope._goal = {};
        $scope.sportsList = [{ Id: 1, Value: 'Baseball' }];
        $scope.isSportsEnabled = false;
        $scope.sportsId = $scope.sportsList[0].Id;
        $scope._newGoal = {};
        $scope._newMeasurement = {};
        $scope.goalMeasurementList = [];
        $scope.goalChartData = [];
        var selectedGoalId = 0;

        var initGoal = function () {
            $scope._newGoal = {
                PlayerGoalId: 0,
                GoalName: '',
                PBTemplateCategoryId: '',
                PBActivityId: '',
                InitialMeasurement: '',
                TargetMeasurement: '',
                MeasurementTypeId: '',
                MeasurementUnitId: '',
                StartDate: moment(),
                TargetDate: moment(),
                IsComplete: false
            };
        }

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

        var initMeasurement = function () {
            $scope._newMeasurement = {
                PlayerGoalMeasurementId: 0,
                PlayerGoalId: 0,
                MeasuredDate: moment(),
                MeasuredValue: null
            }
        }

        initGoal();
        initMeasurement();

        var getCatagoryList = function () {
            API.get("/Ddl/GetCatagoryList").then(function (data) {
                $scope.catagoryList = data;
                $scope._newGoal.PBTemplateCategoryId = ($scope.catagoryList.length > 0) ? $scope.catagoryList[0].Id : '';
            });
        };
        getCatagoryList();

        var getActivityList = function (isInit) {
            var params = {
                OrganizationId: 0,
                PBActivityTypeId: 0,
                Page: 1,
                PageSize: 200,
                SearchText: ''
            };

            API.getWithParams('/activitybuilder/SearchInPb', params).then(function (data) {
                try {
                    if (data['Data']['Activity'] && data['Data']['Activity'].length) {
                        $scope.activityList = data['Data']['Activity'];
                        if (isInit) {
                            $scope._newGoal.PBActivityId = $scope.activityList[0].PBActivityId;
                        }
                    }
                } catch (e) {
                    console.log(e);
                }
            });
        };
        getActivityList(false);

        var getMeasurementUnitList = function (isInit) {
            API.get("/Ddl/GetMeasurementUnits/" + $scope._newGoal.MeasurementTypeId).then(function (data) {
                if (data && data.length) {
                    $scope.measurementUnits = data;
                    if (isInit) {
                        $scope._newGoal.MeasurementUnitId = data[0].Id;
                    }
                }
            });
        };

        var getMeasurementTypeList = function (isInit) {
            API.get("/Measurement/GetUnitTypeList").then(function (data) {
                if (data && data.length) {
                    $scope.measurementTypes = data;
                    if (isInit) {
                        $scope._newGoal.MeasurementTypeId = data[0].Id;
                        getMeasurementUnitList(true);
                    }
                }
            });
        };
        getMeasurementTypeList(true);

        var getRemainingDays = function () {
            try {
                $scope.remainingDays = moment($filter('date')($scope._goal.TargetDate, "MM/dd/yyyy")).diff(moment((new Date()).toString()).format('MM/DD/YYYY'), 'days');
            } catch (e) {
                $scope.remainingDays = '';
            }
        }

        $scope.getGoalDifference = function () {
            return $scope._goal.TargetMeasurement - ($scope._goal.LastMeasuredValue || $scope._goal.InitialMeasurement);
        }

        $scope.getProgressPercentage = function (goal) {
            try {
                var lastMeasuredValue = goal.LastMeasuredValue;
                if (!lastMeasuredValue) {
                    lastMeasuredValue = goal.InitialMeasurement;
                }
                var f = goal.TargetMeasurement - goal.InitialMeasurement;
                var a = goal.InitialMeasurement - lastMeasuredValue;
                var percent = (a / f) * 100;
                percent = Math.floor(percent);
                percent = (percent > 0) ? percent : percent * (-1);
                percent = percent > 100 ? 100 : percent < 0 ? 0 : percent;
                //goal.Progress = percent;
                return percent;
            } catch (e) {
                //goal.Progress = 0;
                return 0;
            }
        }

        var generateMeasurementGrid = function () {
            var measurementGridHtml = '<div class="maingrid" options="measurementGrid_kOptions" kendo-grid="measurementGrid"></div>';
            $("#measurementGrid").html("").append(measurementGridHtml);
            $compile($("#measurementGrid").contents())($scope);
        }

        $scope.getGoalDetailById = function (id, isInit) {
            selectedGoalId = id;
            API.get("/PlayerSettings/GetGoalDetails/" + id).then(function (data) {
                if (data.Data) {
                    $scope._goal = data.Data;
                    getRemainingDays();
                    $(".goal-only").css({ "background-color": "" });
                    $("#goal-" + id).css({ "background-color": "#E6E7E8" });
                    if (isInit) {
                        generateMeasurementGrid();
                        $scope.getProgressPercentage(id);
                    }
                }
                else {
                    $scope._goal = {};
                }
            });
        }

        var getGoalList = function (isInit) {
            var params = {
                PlayerGoalId: 0,
                Page: 1,
                PageSize: 50,
                UserId: 0
            };
            if (_isParent)
                params.UserId = _selectedChildUserId;
            API.getWithParams("/PlayerSettings/GetGoals", params).then(function (data) {
                if (data.Data) {
                    var length = data.Data['Goals'].length;
                    $scope.goalList = data.Data['Goals'];
                    if (isInit) {
                        if (length) {
                            $scope.getGoalDetailById($scope.goalList[0].PlayerGoalId, true);
                        }
                        //reload measurement list
                    }
                    else {
                        $scope.getGoalDetailById(selectedGoalId, true);
                    }
                }
            });
        }

        getGoalList(true);

        $scope.onCategoryChange = function () {
            try {
                var tempCategoryName = global.getMatchedPropertyByProperty($scope.catagoryList, 'Id', $scope._newGoal.PBTemplateCategoryId, 'Value');

                if (tempCategoryName === 'Sports') {
                    $scope.isSportsEnabled = true;
                }
                else {
                    $scope.isSportsEnabled = false;
                }
            } catch (e) {
                $scope.isSportsEnabled = false;
            }
        }

        $scope.getMeasurementUnitByTypeId = function () {
            getMeasurementUnitList();
        };

        var isTargetMet = function () {
            var isComplete = false;
            if ($scope._goal.TargetMeasurement > $scope._goal.InitialMeasurement) {
                isComplete = ($scope._goal.LastMeasurement >= $scope._goal.TargetMeasurement);
            }
            else {
                isComplete = ($scope._goal.LastMeasurement <= $scope._goal.TargetMeasurement);
            }
            return isComplete;
        }

        var reloadModule = function () {
            getGoalList(false);
        }

        $scope._saveGoal = function (isComplete, triggerClickEvent) {
            $scope._newGoal.IsComplete = isComplete == true ? true : false;

            var saveGoalObj = {
                PlayerGoalId: $scope._newGoal.PlayerGoalId,
                GoalName: $scope._newGoal.GoalName,
                PBTemplateCategoryId: $scope._newGoal.PBTemplateCategoryId,
                PBActivityId: $scope._newGoal.PBActivityId,
                InitialMeasurement: $scope._newGoal.InitialMeasurement,
                TargetMeasurement: $scope._newGoal.TargetMeasurement,
                MeasurementTypeId: $scope._newGoal.MeasurementTypeId,
                MeasurementUnitId: $scope._newGoal.MeasurementUnitId,
                StartDate: $scope._newGoal.StartDate,
                TargetDate: $scope._newGoal.TargetDate,
                IsComplete: $scope._newGoal.IsComplete,
                UserId: 0
            };

            if (saveGoalObj.StartDate) {
                saveGoalObj.StartDate = moment(saveGoalObj.StartDate);
            }
            if (saveGoalObj.TargetDate) {
                saveGoalObj.TargetDate = moment(saveGoalObj.TargetDate);
            }

            if (_isParent)
                saveGoalObj.UserId = _selectedChildUserId;
            API.post("/PlayerSettings/GoalUpdate", JSON.stringify(saveGoalObj)).then(function (data) {
                if (triggerClickEvent !== false) {
                    $("#goalSettingCloseBtn").trigger('click');
                }
                initGoal();
                reloadModule();
            });
        };

        $scope._deleteGoal = function (id) {


            if (confirm("Do you want to delete?")) {


                API.delete("/PlayerSettings/GoalDelete/" + id).then(function (data) {
                    reloadModule();
                    global.slideModalShow('#goalSetting', '.page-header');
                    $('#goalSetting.popupSlide').removeAttr('size');
                });
            }

        }

        $scope._editGoal = function (goal) {

            console.log(JSON.stringify(goal));
            //$filter('date')(date[item.date, "dd/MM/yyyy"])
            goal.StartDate = $filter('date')(goal.StartDate, "MM/dd/yyyy");
            goal.TargetDate = $filter('date')(goal.TargetDate, "MM/dd/yyyy");
            angular.copy(goal, $scope._newGoal);
            getMeasurementUnitList(false);
            global.slideModalShow('#goalSetting', '.page-header');
        }

        $scope._setAsComplete = function (isComplete) {
            angular.copy($scope._goal, $scope._newGoal);
            $scope._saveGoal(isComplete, false);
        }

        $scope.measurementGrid_kOptions = {
            dataSource: {
                schema: {
                    data: function (data) {
                        return data["GoalMeasurement"] || [];
                    },
                    total: function (data) {
                        return data["Pagination"].TotalRecords || 0;
                    }
                },
                transport: {
                    read: function (e) {
                        if (!$scope._goal.PlayerGoalId) {
                            e.success({});
                        }
                        var filterOptions = {
                            PlayerGoalId: $scope._goal.PlayerGoalId || 0,
                            Page: e.data.page,
                            PageSize: e.data.pageSize
                        };
                        API.getWithParams('/PlayerSettings/GoalMeasurementGet', filterOptions).then(function (data) {
                            // $scope.goalChartData = data.Data.GoalMeasurement;
                            $scope.goalChartData = [];
                            angular.forEach(data.Data.GoalMeasurement, function (item, key) {
                                item.MeasuredDateDisplayFormat = $filter('date')(item.MeasuredDate, "MM/dd/yyyy");
                                //console.log(item.MeasuredDateDisplayFormat);
                                $scope.goalChartData.push(item);
                            })
                            e.success(data["Data"]);
                        });
                    }
                },
                pageSize: 20,
                serverPaging: true,
                serverSorting: false
            },
            rowTemplate: kendo.template($("#measurementRowTemplate").html()),
            sortable: false,
            pageable: true,
            columns: [{
                title: "Measured date",
                field: "MeasuredDate",
                width: 180
            }, {
                title: "Measurement",
                field: "MeasuredValue",
                width: 100
            }, {
                title: "Actions",
                width: 200
            }]
        };

        $scope._saveMeasurement = function () {
            $scope._newMeasurement.PlayerGoalId = $scope._goal.PlayerGoalId;
            var saveMeasurementObj = {
                PlayerGoalMeasurementId: $scope._newMeasurement.PlayerGoalMeasurementId,
                PlayerGoalId: $scope._newMeasurement.PlayerGoalId,
                MeasuredDate: $scope._newMeasurement.MeasuredDate,
                MeasuredValue: $scope._newMeasurement.MeasuredValue
            };
            if (saveMeasurementObj.MeasuredDate) {
                saveMeasurementObj.MeasuredDate = moment(saveMeasurementObj.MeasuredDate);//.format('MM-DD-YYYY HH:mm:ss');
            }

            API.post("/PlayerSettings/GoalMeasurementUpdate", JSON.stringify(saveMeasurementObj)).then(function (data) {
                $("#measurementCloseBtn").trigger('click');
                initMeasurement();
                if (isTargetMet()) {
                    dialogService.showDialog('Goal completed', 'Do you want to set this goal as completed?').then(function () {
                        $scope._setAsComplete(true);
                    }, function () {
                        reloadModule();
                    });
                }
                else {
                    reloadModule();
                }
                global.slideModalShow('#measurementSlider', '.page-header', 'S');
                $('#measurementSlider.popupSlide').removeAttr('size');
            });
        }

        $scope._deleteMeasurement = function (id) {

            if (confirm('Do you want to delete??')) {
                API.delete("/PlayerSettings/GoalMeasurementDelete/" + id).then(function (data) {
                    reloadModule();
                });
            }
        }

        $scope._editMeasurement = function (m) {
            angular.copy(m, $scope._newMeasurement);
            $scope._newMeasurement.MeasuredDate = moment($scope._newMeasurement.MeasuredDate).format('MM/DD/YYYY HH:mm a');
            global.slideModalShow('#measurementSlider', '.page-header', 'S');
        }

        // chart options
        $scope.chartOptions = {
            title: {
                position: "bottom",
                text: "Goal Progress Chart",
                font: "12px sans-serif",
            },
            legend: {
                visible: true
            },
            chartArea: {
                width: 450,
                height: 300
            },
            seriesDefaults: {
                type: "line",
                labels: {
                    visible: false,
                    background: "transparent",
                    template: "#= category #: #= value#"
                }

            },
            series: [{
                type: "line",
                field: "MeasuredValue",
                categoryField: "MeasuredDateDisplayFormat",
                testCatagory: "PlayerGoalMeasurementId"
            }],
            categoryAxis: {
                labels: {
                    rotation: -45,
                    step: 1,
                    skip: 0
                }
            },
            valueAxis: [{
                title: {
                    text: "Measurements",
                    font: "12px sans-serif"
                }
            },
            {
                visible: false
            }],
            tooltip: {
                visible: true,
                format: "{0}",
                template: "#= value #<br/>#= category # "
            },
        };

        $scope.progressBarOptions = function (g) {
            return {
                min: 0,
                max: 100,
                value: $scope.getProgressPercentage(g),
                type: "percent"
            };
        }

        //Goal slider
        $("#btnAddNewGoal").click(function (e) {
            if ($scope.activityList && $scope.activityList.length > 0) {
                $scope._newGoal.PBActivityId = $scope.activityList[0].PBActivityId;
            }
            global.slideModalShow('#goalSetting', '.page-header');
        });
        $("#goalSettingCloseBtn").click(function (e) {
            global.slideModalShow('#goalSetting', '.page-header');
            $('#goalSetting.popupSlide').removeAttr('size');
            $scope._newGoal = {};
            $scope.$apply();
        });
        $('#goalSettingCompExp').click(function () {
            global.slideModalMinMax('#goalSetting', '.page-header');
        });

        // Measurement slider
        $("#btnAddNewMeasurement").click(function (e) {
            global.slideModalShow('#measurementSlider', '.page-header', 'S');
        });
        $("#measurementSliderCloseBtn").click(function (e) {
            global.slideModalShow('#measurementSlider', '.page-header', 'S');
            $('#measurementSlider.popupSlide').removeAttr('size');
            $scope._newMeasurement = {};
        });
        $('#measurementSliderCompExp').click(function () {
            global.slideModalMinMax('#measurementSlider', '.page-header', 'S');
        });

    }]);

})();