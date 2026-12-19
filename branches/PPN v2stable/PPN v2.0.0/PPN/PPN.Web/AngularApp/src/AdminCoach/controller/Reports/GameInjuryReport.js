
(function (module) {

    module.controller('GameInjuryReportCtrl', ['$scope', 'API', '$location', 'localStorageService', '$compile',
        function ($scope, API, $location, localStorageService, $compile) {

            window.document.title = "Game Injury Report";

            var isPrintReportSection = false;
            var _orgId = localStorageService.getOrgId();
            var _seasonId = localStorageService.getSeasonId();

            $scope.yearLookup = [];
            var currentYear = parseInt(moment.utc().format("YYYY"));
            $scope._filter = {
                SeasonTeamId: "",
                ChartType: "line",
                FromYear: currentYear - 3,
                ToYear: currentYear + 2,
                FromYearCol: currentYear
            }

            var chartAreaV = { width: 500 };

            //fill years
            for (var i = (currentYear - 4) ; i < (currentYear + 5) ; i++) {
                $scope.yearLookup.push({
                    Id: i,
                    Value: i
                });
            }

            var urlData = $location.search();
            if (window.location.href.indexOf('gameinjuryreportPrint') > -1) {
                isPrintReportSection = true;
            }
            var fromBroadCastSeasionTeamId = 0;
            $scope.seasonTeamLookup = [];
            var getActiveSeasonTeamList = function () {
                API.get("/Organization/GetOrgActiveSeasonTeams/" + _orgId + "/" + _seasonId + "/true").then(function (data) {
                    data = data.Data;
                    $scope.seasonTeamLookup = data;
                    if (data && data.length) {
                        $scope._filter.SeasonTeamId = isPrintReportSection ? urlData.St : $scope.seasonTeamLookup[0].Id;
                        if (fromBroadCastSeasionTeamId > 0) {
                            $scope._filter.SeasonTeamId =parseInt(fromBroadCastSeasionTeamId);
                        }
                        if (isPrintReportSection) {
                            $scope._filter.ChartType = urlData.Ct;
                            var data = global.getMatchedPropertyByProperty($scope.seasonTeamLookup, 'Id', urlData.St, null);

                            $scope.selectedTeamName = data.Value;
                            $scope.selectedFromYear = urlData.Fy;
                            $scope.selectedToYear = urlData.Ty;
                            $scope.selectedFromYearCol = urlData.FyCol;

                            $scope._filter.FromYear = urlData.Fy;
                            $scope._filter.ToYear = urlData.Ty;
                            $scope._filter.FromYearCol = urlData.FyCol;

                            chartAreaV = { width: 900, height: 500 };
                            renderChart();
                        } else {
                            renderChart();
                        }

                    }
                });
            }
            getActiveSeasonTeamList();

            //color codes for yearly chart - add colors if number of years increases
            var colorCodes = ['#009494', '#e00000', '#a7fb26', '#960096', '#1072A3', '#73d7e8', '#8B0000', '#00a000', '#FFB800'];

            // pivot by SeasonYear
            var yearSeriesParser = function (data) {
                var fromYear = $scope._filter.FromYear;
                var toYear = $scope._filter.ToYear;
                var list = null;
                var series = [];
                var obj = null;

                var maxRowNum = Math.max.apply(Math, data.map(function (o) { return o.RowNumber; }));

                for (var i = 1; i <= maxRowNum; i++) {
                    list = global.getMatchedListByProperty(data, "RowNumber", i);
                    if (list) {
                        for (var j = 0; j < list.length; j++) {
                            obj = {
                                RowNumber: i,
                                StartDate: list[j].StartDate
                            };
                            obj["Year" + list[j].SeasonYear.toString()] = list[j].AvailablePercent;
                            series.push(obj);
                        }
                    }
                }
                return series;
            }

            var renderChart = function () {
                //var BAR_SIZE = 20;
                if ($scope._filter.ChartType === "column") {

                    var fromYearCol = $scope._filter.FromYearCol;
                    //  var toYearCol = $scope._filter.ToYear;

                    $scope.chartOptions = {
                        dataSource: {
                            transport: {
                                read: function (e) {
                                    if ($scope._filter.SeasonTeamId > 0) {
                                        var paramsColumn = {
                                            SeasonTeamId: $scope._filter.SeasonTeamId,
                                            FromYear: fromYearCol,
                                            ToYear: fromYearCol
                                        }
                                        API.getWithParams("/report/SeasonTeamGameAvailableReportGet", paramsColumn, { ShowLoader: true }).then(function (data) {
                                            e.success(data.Data);
                                        });
                                    }
                                    else {
                                        e.success([]);
                                    }
                                }
                            },
                            sort: {
                                field: "StartDate",
                                dir: "asc"
                            }
                        },
                        // chartArea: chartAreaV,
                        theme: "blueopal",
                        title: {
                            text: "Game Availability Bar Chart"
                        },
                        legend: {
                            visible: true,
                            position: 'bottom'
                        },
                        seriesDefaults: {
                            type: "column",
                            stack: true,
                            labels: {
                                visible: false,
                                template: "#= category #: #= value#"
                            },
                            gap: 10,
                            //visual: function (e) {
                            //    //create the default visual
                            //    var visual = e.createVisual();
                            //    //scale it so that it has the predefined size
                            //    visual.transform(kendo.geometry.transform().scale(1, 20 / e.rect.size.width, e.rect.center()));
                            //    return visual;
                            //}


                        },
                        //{
                        //    markers: {
                        //        visible: false,
                        //        background: "green",
                        //        size: 30
                        //    }
                        //},
                        series: [{
                            field: "Available",
                            categoryField: "StartDate",
                            name: "Available"

                        }, {
                            field: "OnLoan",
                            categoryField: "StartDate",
                            name: "On Loan"

                        }, {
                            field: "UnAvailable",
                            categoryField: "StartDate",
                            name: "Unavailable",
                            color: "#a00000"
                        }],
                        categoryAxis: {
                            labels: {
                                rotation: "auto",
                                template: "#= moment.utc(value).format('MM/DD/YYYY')#"
                            },
                            title: {
                                font: "13px sans-serif"
                            },
                            majorGridLines: {
                                visible: true
                            }
                        },
                        valueAxis: {
                            title: {
                                text: "Number of players",
                                font: "13px sans-serif"
                            },
                            //labels: {
                            //    format: "N0"
                            //},
                            line: {
                                visible: true
                            },
                            minorGridLines: {
                                visible: true
                            },
                            min: 0,
                            majorUnit: 5
                        },
                        tooltip: {
                            template: "#= series.name #: #= value #",
                            visible: true
                        },
                        //To set the width of the chart area:
                        chartArea: {
                            width: (isPrintReportSection) ? 900 : 1600
                        }

                    };
                }
                else if ($scope._filter.ChartType === "line") {
                    var series = [];
                    var fromYear = $scope._filter.FromYear;
                    var toYear = $scope._filter.ToYear;
                    for (var i = fromYear; i <= toYear; i++) {
                        series.push({
                            field: "Year" + i.toString(),
                            categoryField: "RowNumber",
                            name: i.toString(),
                            color: colorCodes[i - fromYear]
                        });
                    }
                    $scope.chartOptions = {
                        dataSource: {
                            transport: {
                                read: function (e) {
                                    if ($scope._filter.SeasonTeamId > 0) {
                                        var params = {
                                            SeasonTeamId: $scope._filter.SeasonTeamId,
                                            FromYear: fromYear,
                                            ToYear: toYear
                                        }
                                        API.getWithParams("/report/SeasonTeamGameYearlyAvailableReportGet", params, { ShowLoader: true }).then(function (data) {
                                            data = yearSeriesParser(data.Data);
                                            e.success(data);
                                        });
                                    }
                                    else {
                                        e.success([]);
                                    }
                                }
                            },
                            sort: {
                                field: "StartDate",
                                dir: "asc"
                            }
                        },
                        //chartArea: chartAreaV,
                        theme: "blueopal",
                        legend: {
                            visible: true,
                            position: 'bottom'
                        },
                        title: {
                            text: "Game Availability Yearly Chart (%)"
                        },
                        seriesDefaults: {
                            type: "line",
                            //stack: true,
                            labels: {
                                visible: false,
                                template: "#= category #: #= value#"
                            },
                            gap: 10,
                            markers: {
                                visible: true,
                                size: 3
                            }
                        },
                        series: series,
                        categoryAxis: {
                            labels: {
                                rotation: "auto",
                                template: "#= value#"
                            },
                            title: {
                                font: "13px sans-serif"
                            },
                            majorGridLines: {
                                visible: true
                            },
                            minorGridLines: {
                                visible: true
                            }
                        },
                        valueAxis: {
                            title: {
                                text: "Availability Percent",
                                font: "13px sans-serif"
                            },
                            labels: {
                                format: "{0}%"
                            },
                            line: {
                                visible: true
                            },
                            majorGridLines: {
                                visible: true
                            },
                            minorGridLines: {
                                visible: true
                            },
                            min: 0,
                            max: 102,
                            majorUnit: 10
                        },
                        tooltip: {
                            template: "#= value #% (#= series.name #)",
                            visible: true
                        },
                        //To set the width of the chart area:
                        chartArea: {
                            width: (isPrintReportSection) ? 900 : 1600
                        }
                    };
                }
                $("#gameInjuryChartWrap").html("").append('<div kendo-chart k-options="chartOptions" id="gameInjuryChart"></div>');
                $compile($("#gameInjuryChartWrap").contents())($scope);
            }

            $scope.refreshChart = function (val) {
                if (val === 'column' || val === 'line') {
                    $scope._filter.ChartType = val;
                }
                renderChart();
            }

            $scope.printReportGameInjury = function () {
                window.open(baseURL + '/admin-c#/gameinjuryreportPrint?'
                   + 'Ct=' + $scope._filter.ChartType
                   + '&St=' + $scope._filter.SeasonTeamId
                   + '&Fy=' + $scope._filter.FromYear
                   + '&FyCol=' + $scope._filter.FromYearCol
                   + '&Ty=' + $scope._filter.ToYear
                   , '_blank');
            };

            if (isPrintReportSection) {
                setTimeout(function () {
                    window.print();
                    setTimeout(window.close, 200);
                }, 3000);
            }

            $scope.$on('getGameInjuryReport', function (evt, data) {
                fromBroadCastSeasionTeamId = data.TeamId;
                getActiveSeasonTeamList();
            })



        }]);

})(angular.module('AdminCoachModuleSPA'));