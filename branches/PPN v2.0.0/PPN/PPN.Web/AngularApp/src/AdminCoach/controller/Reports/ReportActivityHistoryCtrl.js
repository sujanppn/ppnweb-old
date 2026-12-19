
(function (module) {

    module.controller('ReportActivityHistoryCtrl', ['$scope', 'API', '$compile', function ($scope, API, $compile) {

        document.title = 'Activity History Report';

        var isMobNTab = window.global.isTabOrMobile;
        $scope.isMobNTab = false;

        if (isMobNTab) {
            $scope.isMobNTab = true;
        }

        var _orgId = 0;
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = parseInt(localStorage._OrgId);
        }

        var _seasonId = 0;
        if (localStorage._OrgSeasonId && localStorage._OrgSeasonId !== '0') {
            _seasonId = parseInt(localStorage._OrgSeasonId);
        }

        $scope.filter = {
            OrganizationId: _orgId,
            FromDate: moment().subtract(30, "days").format("MM/DD/YYYY"),
            ToDate: moment().format("MM/DD/YYYY"),
            TimeZoneIdentifier: global.userTimezoneOffset,
            EventTypeLookUpName: "program",
            EventMetaId: "",
            IsSurvey: false,
            NumOfRow: 10,
            SelectedActivity: [],
            EventMetaId: ''
        };

        $scope._lookupActivity = [];
        $scope._lookupEvents = [];
        $scope._isFirstlookupEvents = true;
        $scope._avtivityReportHistory = {};
        $scope.lookUpMeasurmentTypeList = [];
        $scope.mesurmentTypeId = '';
        $scope._avtivityReportList = [];
        $scope.currentUnit = '';


        //EVENT TYPE LIST
        $scope.getEventList = function () {

            $scope._lookupEvents = [];
            $scope.filter.EventMetaId = '';
            $scope._lookupActivity = [];
            $scope.filter.selectedActivity = '';
            API.getWithParams('/report/EventListByFilter', $scope.filter, { ShowLoader: true }).then(function (data) {
                if (data.Data !== undefined && data.Data !== null) {
                    $scope._lookupEvents = data.Data;
                    $scope._isFirstlookupEvents = false;
                }

            }, function (res) {

            });

        };
        //END EVENT TYPE LIST


        $scope.getActivityLookUP = function (item) {

            $scope._lookupActivity = [];
            var programTpId = global.getMatchedPropertyByProperty($scope._lookupEvents, "EventMetaId", item, "PBTemplateId");

            if (programTpId > 0) {
                API.get('/activitybuilder/GetActivityListByPBTemplateId/' + programTpId, { ShowLoader: true }).then(function (data) {

                    $scope._lookupActivity = data.Data;
                });
            } else {

                alert('Program activity not assigned !');
            }

        };

        //$scope.getActivityMeasurementType = function (activityId) {
        //    API.get('/activitybuilder/GetActivityMeasurementTypesDll/' + 1206, { ShowLoader: true }).then(function (data) {
        //       // alert(JSON.stringify(data.Data));
        //        $scope.lookUpMeasurmentTypeList = data.Data;
        //       // alert($scope.lookUpMeasurmentTypeList[0].Id);
        //        $scope.mesurmentTypeId = $scope.lookUpMeasurmentTypeList[0].Id;
        //    });
        //};

        var getOrgSeasonList = function () {

            API.get('/Organization/getcurrentpastorgseason/' + _orgId).then(function (data) {

                if (data.Data.length > 0) {
                    $scope._lookupSeasonList = data.Data;
                }

            });
        }; getOrgSeasonList();

        var getSeationTeamList = function (seasonId) {
            $scope._lookupSeasonTeamList = [];
            $scope.seasonTeamId = '';
            API.get('/CoachProfile/GetMyTeams/' + _orgId + '/' + $scope.seasonId, { ShowLoader: true }).then(function (data) {
                $scope._lookupSeasonTeamList = data.Data;
            });

        };

        $scope.changeSeasion = function (seasonId) {
            $scope.seasonId = seasonId;
            getSeationTeamList(seasonId);
        };

        $scope.changeSeasionTeam = function (seasonTeamId) {
            $scope.seasonTeamId = seasonTeamId;
        };

        //GET REPORT HISTORY(SEARCH BUTTON CALL FUNCTUON)
        $scope._searchReports = function () {
            var filterModel = {
                OrganizationId: 2,
                ActivityId: 1205,
                SeasonTeamId: 111,
               // UserId: '4,7',
            };
            API.getWithParams('/report/PlayerActivityHistoryReport', filterModel, { ShowLoader: true }).then(function (data) {

                if (data.Data !== undefined && data.Data !== null) {
                    $scope._avtivityReportHistory = data.Data;

                    createLookupMeasurementType();

                    pushActivityAndCategories();

                }

            }, function (res) {

            });
        };
        //END GET REPORT HISTORY(SEARCH BUTTON CALL FUNCTUON)


        //LOOKUP FOR MEASUREMNET TYPE
        var createLookupMeasurementType = function () {
            var lookupModel = {};
            var lookupArray = [];
            angular.forEach($scope._avtivityReportHistory.activityReportMeasurementUnits.measurementDetail, function (item, indexOuter) {
                lookupModel = {};
                if (item.MeasurementValue != null && item.MeasuredValue != "") {
                    lookupModel.DisplayId = indexOuter + 1;
                    lookupModel.TypeName = item.MeasurementValue;
                    lookupModel.TypeUnit = item.MeasurementUnit;
                    lookupArray.push(lookupModel);
                }
            });
            $scope.lookUpMeasurmentTypeList = lookupArray;
            $scope.mesurmentTypeId = $scope.lookUpMeasurmentTypeList[0].DisplayId;
            $scope.currentUnit = global.getMatchedPropertyByProperty($scope.lookUpMeasurmentTypeList, "DisplayId", $scope.mesurmentTypeId, "TypeUnit");
        };
        //END LOOKUP FOR MEASUREMNET TYPE

        //ON CHANGE MEASUREMENT TYPE
        $scope.displayMeasurmentTypeValue = function (mesurmentTypeId) {
            $scope.mesurmentTypeId = mesurmentTypeId;
            $scope.currentUnit = global.getMatchedPropertyByProperty($scope.lookUpMeasurmentTypeList, "DisplayId", $scope.mesurmentTypeId, "TypeUnit");
            pushActivityAndCategories();
        };
        //END CHANGE MEASUREMENT TYPE
              
        //DISPLAYING CHART
        $scope.activityMeasuredValueData = [];
        $scope.categoriesDateArray = [];

        $scope.chartType = 'line';
        var chartOptionsForActivity = function () {
            $scope.chartOptions = {
                //renderAs: "canvas",
                //theme: "blueopal",
                title: {
                    position: "bottom",
                    text: "Activity Report Chart",
                    font: "12px sans-serif",
                },
                legend: {
                    visible: true,
                    position: 'bottom'
                },
                seriesDefaults: {
                    type: $scope.chartType, //"line",
                    labels: {
                        visible: false,
                        template: "#= category #: #= value#"
                    }
                },

                series: $scope.activityMeasuredValueData,
                //series: [
                //{ name: "mjrodan", data: [10, 20, 30, 40] },
                //{ name: "dallas", data: [20, 30, 40, 30] }
                //],
                categoryAxis: {
                    //  categories: ['6/2', '6/2', '6/2', '6/5'],
                    categories: $scope.categoriesDateArray,
                    labels: {
                        rotation: "auto"
                    },
                    title: {
                        text: "",
                        font: "12px sans-serif"
                    }
                },
                valueAxis: {
                    title: {
                        text: "Measurements (Unit:-" + $scope.currentUnit + ")",
                        font: "13px sans-serif"
                    }
                },
                tooltip: {
                    visible: true,
                    template: "#= value #  " + $scope.currentUnit + " <br/>#= category #",
                }
            };

            $("#ActivityRptChartWrap").html("").append('<div kendo-chart k-options="chartOptions" k-data-source="_kpmReportData.Measurements" id="ActivityRptChart"></div>');
            $compile($("#ActivityRptChartWrap").contents())($scope);

        };

        var pushActivityAndCategories = function () {

            $scope.activityMeasuredValueData = [];
            // $scope.categoriesDateArray = [];
            var singleModel = {}// { name: '', data: [] };
            var singleArray = [];
            var categoriesArray = [];

            angular.forEach($scope._avtivityReportHistory.PlayerActivityMeasurementList, function (item, indexOuter) {
                singleModel.name = item.PlayerName;
                singleArray = [];
                angular.forEach(item.playerActivityHistoryMeasurement, function (itemInner, indexInner) {

                    if ($scope.mesurmentTypeId == 1) {
                        singleArray.push(itemInner['MeasuredValue']);
                    } else {

                        singleArray.push(itemInner['MeasuredValue' + $scope.mesurmentTypeId]);
                    }

                    categoriesArray.push(moment(itemInner.CreatedDate).format("MM/DD/YYYY"));
                });
                singleModel.data = singleArray;
                $scope.activityMeasuredValueData.push(singleModel);
                singleModel = {};
            });
            angular.copy(categoriesArray, $scope.categoriesDateArray);
            chartOptionsForActivity();
        };
        //END DISPLAYING CHART
        
        //BAR CHANGE CALLING
        $scope.SelectChartType = function (chartType) {
            //alert(chartType);
            $scope.chartType = chartType;
            pushActivityAndCategories();
        }
        //End BAR CHANGE CALLING


        //print report section
        function nWin() {
            //var w = window.open();
            //var html = $("#toNewWindow").html();

            //$(w.document.body).html(html);
            //w.print();

            var divToPrint = document.getElementById('toNewWindow');
            var htmlToPrint = '' +
               '<style type="text/css">' +
                'table.mytable,table.mytable th,td {' +
                'border: none !important;' +
                'padding: 10px;' +
                +
                '}' +
                'table{' +
                'width: 100%;' +
                '}' +
                'th, td{' +
                'border: none !important;' +
                'padding: 10px;' +
                '}' +
                '</style>';
            htmlToPrint += divToPrint.outerHTML;
            newWin = window.open("");
            newWin.document.write(htmlToPrint);
            newWin.print();
            newWin.close();
        };

        $scope.printReport = function () {
            nWin();
        };
        //end print report section

    }]);

})(angular.module('AdminCoachModuleSPA'));