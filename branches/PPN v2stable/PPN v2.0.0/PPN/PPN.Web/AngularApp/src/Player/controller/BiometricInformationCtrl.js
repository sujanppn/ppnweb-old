




(function () {

    angular.module('PlayerModuleSPA')
    .controller('BiometricInformationCtrl', ['$scope', 'API', function ($scope, API) {
        $scope._biometricInfo = {
            BiometricInfoId: 0,
            MeasurementDate: moment(new Date()).format('MM/DD/YYYY h:mm A'),
            BodyWeight: null,
            WeightUnitId: 10,
            HeightFt: null,
            HeightIn: null,
            HeartRate: null,
            BloodPressureSystolic: null,
            BloodPressureDiastolic: null,
            BodyFatPercentage: '',
        }



        var getLastBiometric = function () {
            API.get('/PlayerSettings/GetCurrentBiometric').then(function (data) {
                $scope.lastBiometric = data.Data;
                $scope.biometricInfogGrid_kOptions = biometricMeasurementList;
            });
        };
        getLastBiometric();




        var biometricMeasurementList = {
            dataSource: {
                schema: {
                    data: function (data) {
                        return data.Data['BiometricInformationViewModel'];
                    },
                    total: function (data) {
                        return data.Data['Pagination'].TotalRecords;//data;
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

                        var filterOptions = {
                            Page: e.data.page,
                            PageSize: e.data.pageSize,
                            Direction: dir,
                            Field: field,
                            SearchText: ""
                        };

                        API.getWithParams('/PlayerSettings/GetBiometricInformationList', filterOptions).then(function (data) {
                            e.success(data);
                        });
                    }
                },
                pageSize: 10,
                serverPaging: true,
                serverSorting: true
            },
            rowTemplate: kendo.template($("#biometricInfoTemplate").html()),
            sortable: true,
            pageable: true,
            pageable: {
                pageSize: 10,
                pageSizes: [10, 15, 20, 50]
            },
            columns: [{
                title: "DATE",
                field: "MEASUREMENT DATE",
                width: "18%"
            }, {
                title: "BIOMETRIC INFORMATION",
                field: "BodyWeight",
                width: "44%"
            }, {
                title: "MEASURED BY",
                field: "UserId",
                width: "15%"
            }, {
                title: "ACTIONS",
                width: "20%"
            }]
        }

        $scope._cancel = function () {
            $scope._biometricInfo = {};
            global.slideModalShow('#biometricInfoSetting', '.page-header');
        };
        $scope._editBiometricInfo = function (item) {
            $scope._biometricInfo = {};
            angular.copy(item, $scope._biometricInfo);
            $scope._biometricInfo.MeasurementDate = moment($scope._biometricInfo.MeasurementDate).format('MM/DD/YYYY h:mm A'),
            global.slideModalShow('#biometricInfoSetting', '.page-header');
        };
        $scope._addBiometricInfo = function () {
            $scope._biometricInfo = {};
            $scope._biometricInfo.MeasurementDate = moment(new Date()).format('MM/DD/YYYY h:mm A');
            $scope._biometricInfo.WeightUnitId = 10;
            global.slideModalShow('#biometricInfoSetting', '.page-header');

        };


        $scope._saveBiometricInfo = function () {

            if ($scope._biometricInfo.HeightFt > 7) {
                $scope._biometricInfo.HeightFt = 7;
            }
            if ($scope._biometricInfo.HeightIn > 11) {
                $scope._biometricInfo.HeightFt = 11;
            }
            if ($scope._biometricInfo.BodyFatPercentage > 100) {
                $scope._biometricInfo.BodyFatPercentage = 100;
            }
            if ($scope._biometricInfo.BodyWeight > 800) {
                $scope._biometricInfo.BodyWeight = 800;
            }
            var isModelValid = true;
            //moment.utc(new Date()).format('MM/DD/YYYY h:mm a'),
            $scope._biometricInfo.MeasurementDate = moment($scope._biometricInfo.MeasurementDate);
            if (isModelValid) {
                API.post("/PlayerSettings/SaveBiometricInformation", JSON.stringify($scope._biometricInfo)).then(function (data) {
                    global.slideModalShow('#biometricInfoSetting', '.page-header');
                    getLastBiometric();
                    $scope.bioetricInfoGrid.dataSource.read();
                    //$scope.biometricInfogGrid_kOptions = biometricMeasurementList;
                });
            }
        }

        $scope._biometricFieldName = {
            fieldNameList: [
                { Id: 'BodyWeight', Value: 'Body Weight' },
                { Id: 'Height', Value: 'Height' },
                { Id: 'HeartRate', Value: 'Heart Rate' },
                { Id: 'BloodPressure', Value: 'Blood Pressure' },
                { Id: 'BodyFatPercentage', Value: 'Body Fat' },
            ],
            months: [
           { Id: -1, Month: 'All Month', Value: 30 },
           { Id: 1, Month: 'January', Value: 31 },
           { Id: 2, Month: 'February', Value: 28 },
           { Id: 3, Month: 'March', Value: 31 },
           { Id: 4, Month: 'April', Value: 30 },
           { Id: 5, Month: 'May', Value: 31 },
           { Id: 6, Month: 'June', Value: 30 },
           { Id: 7, Month: 'July', Value: 31 },
           { Id: 8, Month: 'August', Value: 31 },
           { Id: 9, Month: 'September', Value: 30 },
           { Id: 10, Month: 'October', Value: 31 },
           { Id: 11, Month: 'November', Value: 30 },
           { Id: 12, Month: 'December', Value: 31 }
            ],
            years: [
                { Id: 2015, Value: 2015 },
                { Id: 2016, Value: 2016 },
                { Id: 2017, Value: 2017 },
                { Id: 2018, Value: 2018 },
                { Id: 2019, Value: 2019 },
            ]
        }
        var getbiometricListFilterByFiledName = function (fieldName, year, month) {
            API.get("/PlayerSettings/GetMeasurementListFilterBiometriAttribute/" + fieldName + "/" + year + "/" + month).then(function (data) {
                $scope.biometricListFilterByFiledName = data.Data;
            });
        };

        //$scope.filterDate = '';
        //var yearMonthIdFormatedInDate = function () {
        //    var date = new Date($scope.year, '01', $scope.month);
        //    $scope.filterDate = date;
        //};


        $scope._getDetilsByFieldName = function (fieldName) {
            $scope.year = ($scope._biometricFieldName.years.length > 0) ? $scope._biometricFieldName.years[0].Id : '';
            $scope.month = ($scope._biometricFieldName.months.length > 0) ? $scope._biometricFieldName.months[0].Id : '';
            $scope.fieldName = fieldName;
            getbiometricListFilterByFiledName(fieldName, $scope.year, $scope.month);
            global.slideModalShow('#biometricGraphSetting', '.page-header');
            //biometricMeasurementChart();
        }

        $scope.selectByFieldName = function () {
            getbiometricListFilterByFiledName($scope.fieldName, $scope.year, $scope.month);
            //var chart = $("#chartType").data("kendoChart");
            //chart.options.series[0].type = $scope.chartType;
            //chart.refresh();
            biometricMeasurementChart();
        };

        $scope._deleteBiometricInfo = function (biometricInfoId) {
            if (confirm('Do you want to delete?')) {
                API.delete("/PlayerSettings/DeleteBiometricInformation/" + biometricInfoId).then(function (data) {
                    getLastBiometric();
                    $scope.bioetricInfoGrid.dataSource.read();
                });
            }
        };
        // Kendo bar chart
        $scope.chartType = 'line';
        var biometricMeasurementChart = function () {

            $scope.line = {
                title: {
                    position: "bottom",
                    text: "Biometric Measurement"
                },
                legend: {
                    visible: true
                },
                chartArea: {
                    background: "",
                },
                seriesDefaults: {
                    labels: {
                        visible: false,
                        background: "transparent",
                        template: "#= category #: #= value#"
                    }
                },
                series: [{
                    type: "line",
                    field: "CommonBiometricAttribute",
                    categoryField: "DisplayDateTimeFormate",
                    testCatagory: "BiometricInfoId",
                }],
                tooltip: {
                    visible: true,
                    format: "{0}"
                }
                //},
                //categoryAxis: {
                //    labels: {
                //        rotation: -90,
                //        step: 1,
                //        skip: 0
                //    }
                //    //categories: ["Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec", "Jan - 2012", "Feb", "Mar", "Apr"],
                //    //axisCrossingValue: [0, 0, 100, 100]
                //} 


            };
            $scope.bar = {
                title: {
                    position: "bottom",
                    text: "Biometric Measurement"
                },
                legend: {
                    visible: true
                },
                chartArea: {
                    background: ""
                },
                seriesDefaults: {
                    labels: {
                        visible: true,
                        background: "transparent",
                        template: "#= category #: #= value#"
                    }
                },
                series: [{
                    type: "bar",
                    field: "CommonBiometricAttribute",
                    categoryField: "DisplayDateTimeFormate",
                    testCatagory: "BiometricInfoId",
                }],
                tooltip: {
                    visible: true,
                    format: "{0}"
                }
                //},
                //categoryAxis: {
                //    labels: {
                //        rotation: 0,
                //        step: 1,
                //        skip: 0
                //    }
                //    //categories: ["Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec", "Jan - 2012", "Feb", "Mar", "Apr"],
                //    //axisCrossingValue: [0, 0, 100, 100]
                //}
            };
        };

        biometricMeasurementChart();

        $scope.onSeriesHover = function (e) {
            kendoConsole.log(kendo.format("event :: seriesHover ({0} : {1})", e.category, e.value));
        };

        $scope.SelectChartType = function () {
            var chart = $("#chartType").data("kendoChart");
            chart.options.series[0].type = $scope.chartType;
            chart.refresh();
            // biometricMeasurementChart();
        };

        //for biometric information setting slider 
        var expandState = false;

        $("#btnBiometricInfo1").click(function (e) {
            global.slideModalShow('#biometricInfoSetting', '.page-header');
        });
        $("#biometricInfoSettingCloseBtn").click(function (e) {
            global.slideModalShow('#biometricInfoSetting', '.page-header');
        });
        //$("#btnCancel").click(function (e) {
        //    global.slideModalShow('#biometricInfoSetting', '.page-header');
        //});

        $('#biometricInfoSettingCompExp').click(function () {
            global.slideModalMinMax('#biometricInfoSetting', '.page-header');
        });



        $("#btnCancel").click(function (e) {
            global.slideModalShow('#biometricGraphSetting', '.page-header');
        });
        $("#biometricGraphSettingCloseBtn").click(function (e) {
            global.slideModalShow('#biometricGraphSetting', '.page-header');
        });

        $('#biometricGraphSettingCompExp').click(function () {
            global.slideModalMinMax('#biometricGraphSetting', '.page-header');
        });
    }]);

})();