
(function (module) {
    function removeA(arr) {
        var what, a = arguments, L = a.length, ax;
        while (L > 1 && arr.length) {
            what = a[--L];
            while ((ax = arr.indexOf(what)) !== -1) {
                arr.splice(ax, 1);
            }
        }
        return arr;
    };

    function removeFunction(myObjects, prop, valu) {
        var newArray = myObjects.filter(function (val) {
            return val[prop] !== valu;
        });
        return newArray;
    }

    module.controller('EvaluationDetailReportPlayerCtrl', ['$scope', 'API', '$http', '$rootScope', '$compile', 'blockUI', '$location', '$timeout',
        function ($scope, API, $http, $rootScope, $compile, blockUI, $location, $timeout) {

            var isPrintReportSection = false;
            var currentPlayerInfo = {};
            $scope.eventMetaId = '';
            $scope.eventTitle = "";
            $scope.playerInfoWithADModel = {};

            $scope.organizationName = "";
            $scope.organizationLogo = "";

            $scope.defaultImg = baseURL + '/Content/images/dummy-profile-img.png';

            $scope.reportParams = {};
            var currentTryoutId = 0;
            var currentOrgId = 0;


            $scope._isShowNoteSection = false;

            var urlData = $location.search();
            if (window.location.href.indexOf('evalreportPrint') > -1) {
                isPrintReportSection = true;
            }

            var valueStorage = localStorage._IsPrintCalled;
            if (isPrintReportSection) {
                localStorage._IsPrintCalled = true;
            }
            $scope.organizatoinRatingList = [];

            var notesDetails = function (orgId) {
                API.get('/OrgSettings/GetOrgEvaluationScoreSettings/' + orgId).then(function (data) {
                    $scope.organizatoinRatingList = [];
                    if (data && data.ScoreColorList.length > 0) {
                        $scope.organizatoinRatingList = data.ScoreColorList;

                        angular.forEach($scope.organizatoinRatingList, function (item,key) {

                            if (item.EvaluationDescription) {
                                $scope._isShowNoteSection = true;
                            }
                        });


                    }
                });
            };


            $scope.$on("EvalReportByPlayer", function (e, params) {

                localStorage._IsPrintCalled = false;
                $scope.reportParams = params;
                $scope.eventMetaId = params.EventMetaId;
                $scope.eventTitle = params.EventTitle;

                getPlayerDetailsWithActivites(params.UserId);
                getProgramReportOfPlayer($scope.eventMetaId, params.UserId);
                getPbTemplateCoachSummary(params.TryoutId);
                currentOrgId = params.OrgId;
                $timeout(function () {
                    notesDetails(params.OrgId);
                }, 500);
            });

            var getPlayerDetailsWithActivites = function (playerId) {

                API.get('/orgplayer/PlayerDetailsofTryout/' + $scope.eventMetaId + '/' + playerId, { ShowLoader: true }).then(function (data) {

                    var tempArray = data.Data.ActivityMeasurements;
                    var tempList = [];
                    for (var i = 0; i < tempArray.length; i++) {
                        var _pbActivityId = global.getMatchedPropertyByProperty(tempList, "ActivityId", tempArray[i].ActivityId, "ActivityId");
                        if (!_pbActivityId) {


                            var model = tempArray[i];

                            if (model && model.MeasuredValueList && model.MeasuredValueList.MeasuredValue.length) {
                                removeA(model.MeasuredValueList.MeasuredValue, 'N/A');
                                removeA(model.MeasuredValueList.MeasuredValue2, 'N/A');
                                removeA(model.MeasuredValueList.MeasuredValue3, 'N/A');
                            }
                            if (model && model.MeasuredValueList && model.MeasuredValueList.EvaluationPoint.length) {
                                model.MeasuredValueList.EvaluationPoint = model.MeasuredValueList.EvaluationPoint.filter(function (returnableObjects) {
                                    return returnableObjects.Code != 'NULL';
                                });
                            }

                            tempList.push(model);
                        }
                    }

                    $scope.playerInfoWithADModel = data.Data;

                    $scope.playerInfoWithADModel.ActivityMeasurements = [];
                    $scope.playerInfoWithADModel.ActivityMeasurements = tempList;


                    $scope.organizationName = data.Data.OrganizationName;
                    $scope.organizationLogo = data.Data.OrganizationLogo ? data.Data.OrganizationLogo : baseURL + "/Content/images/logo.png";

                    global.slideModalShow('#TryOutDetailsReports', '.page-header', 'M');

                    setTimeout(function () {
                        $('.grid').isotope({
                            itemSelector: '.grid-item',
                            percentPosition: true,
                            masonry: {
                                columnWidth: '.grid-sizer'
                            }
                        });
                        //alert(212);
                    }, 1000);

                    if (isPrintReportSection) {
                        getProgramReportOfPlayer($scope.eventMetaId, playerId);
                    }

                });

            };

            $scope.TryOutDetailsReportsCloseBtn = function () {
                global.slideModalShow('#TryOutDetailsReports', '.page-header');
            }

            $scope.TryOutDetailsReportsCompExp = function () {
                global.slideModalMinMax('#TryOutDetailsReports', '.page-header');
            }


            //Program report of player
            $scope._programReportOfPlayer = {};
            var getProgramReportOfPlayer = function (eventMetaId, userId) {
                var input = {
                    EventMetaId: eventMetaId,
                    UserId: userId
                };
                $scope._programReportOfPlayer = {};
                API.getWithParams("/report/ActivityPerformanceReportGet", input).then(function (data) {
                    $scope._programReportOfPlayer = data.Data;
                    renderChart();


                    if (isPrintReportSection) {
                        getPbTemplateCoachSummary(currentTryoutId);
                    }
                });
            }

            var renderChart = function () {

                var activityData = [];
       
                angular.forEach($scope._programReportOfPlayer.Activitys, function (item, key) {
                    var model = global.getMatchedPropertyByProperty(activityData, "PBActivityId", item.PBActivityId);
                    if (!model) {
                        activityData.push(item);
                    }
                });

                var activityValues = $scope._programReportOfPlayer.Values;

                $scope.chartOptions = {};
                $("#evaluationChartWrap").html("");

                for (var i = 0; i < activityData.length; i++) {

                    var a = activityData[i];

                    var d = global.getMatchedListByProperty(activityValues, "PBActivityId", a.PBActivityId);
                    var defaultRank = {};

                    try {
                        if (d && d !== null) {
                            defaultRank = d[0];
                        }
                    }
                    catch (e) {
                    }

                    var _measurementName = '';
                    var _measurementUnitName = '';

                    if (defaultRank && defaultRank.DefaultRankingMeasurement == "1" || defaultRank.DefaultRankingMeasurement == 1) {
                        _measuredValue = "MeasuredValue";

                        _measurementName = a.MeasurementName;
                        _measurementUnitName = a.MeasurementUnitName;
                    }
                    if (defaultRank && defaultRank.DefaultRankingMeasurement == "2" || defaultRank.DefaultRankingMeasurement == 2) {
                        _measuredValue = "MeasuredValue2";

                        _measurementName = a.MeasurementName2;
                        _measurementUnitName = a.MeasurementUnitName2;
                    }
                    if (defaultRank && defaultRank.DefaultRankingMeasurement == "3" || defaultRank.DefaultRankingMeasurement == 3) {
                        _measuredValue = "MeasuredValue3";

                        _measurementName = a.MeasurementName3;
                        _measurementUnitName = a.MeasurementUnitName3;
                    }

                    if (d !== null) {
                        var seriesData = [];

                        var min, max;

                        if (defaultRank && defaultRank.DefaultRankingMeasurement == "1" || defaultRank.DefaultRankingMeasurement == 1) {
                            min = (a.MinValue1 > 0 || a.MinValue1 === null) ? 0 : a.MinValue1;
                            max = a.MaxValue1 ? (a.MaxValue1 + Math.round(a.MaxValue1 / 10)) : 1;
                        }
                        if (defaultRank && defaultRank.DefaultRankingMeasurement == "2" || defaultRank.DefaultRankingMeasurement == 2) {
                            min = (a.MinValue2 > 0 || a.MinValue2 === null) ? 0 : a.MinValue2;
                            max = a.MaxValue2 ? (a.MaxValue2 + Math.round(a.MaxValue2 / 10)) : 1;
                        }
                        if (defaultRank && defaultRank.DefaultRankingMeasurement == "3" || defaultRank.DefaultRankingMeasurement == 3) {
                            min = (a.MinValue3 > 0 || a.MinValue3 === null) ? 0 : a.MinValue3;
                            max = a.MaxValue3 ? (a.MaxValue3 + Math.round(a.MaxValue3 / 10)) : 1;
                        }

                       // var min = (a.MinValue1 > 0 || a.MinValue1 === null) ? 0 : a.MinValue1;
                       // var max = a.MaxValue1 ? (a.MaxValue1 + Math.round(a.MaxValue1 / 10)) : 1;

                        var majorUnit = Math.ceil(Math.round(max / 5) / 5) * 5;
                        //max = max + majorUnit;

                        var mUnitText = "";
                        if (_measurementName) {
                            mUnitText = _measurementName;
                        }
                        if (_measurementUnitName) {
                            mUnitText += " (" + _measurementUnitName + ")";
                        }

                        $scope.chartOptions["PBActivityId" + a.PBActivityId] = {
                            dataSource: {
                                data: d
                            },
                            theme: "blueopal",
                            seriesDefaults: {
                                type: "column",
                                gap: 10
                            },
                            title: {
                                text: a.ActivityName
                            },
                            series: [{
                                field: _measuredValue
                                //categoryField: "PBActivityId"
                            }],
                            categoryAxis: {
                                labels: {
                                    rotation: "auto"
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
                                    text: mUnitText,
                                    font: "13px sans-serif"
                                },
                                line: {
                                    visible: true
                                },
                                minorGridLines: {
                                    visible: true
                                },
                                majorGridLines: {
                                    visible: true
                                },
                                min: min,
                                max: max,
                                majorUnit: majorUnit
                            },
                            tooltip: {
                                template: "#= value #",
                                visible: true
                            },
                            chartArea: {
                                width: 400
                            }
                        };

                        $("#evaluationChartWrap").append('<div class="graph-chart"><div kendo-chart k-options="chartOptions.PBActivityId' + a.PBActivityId + '" id="evaluationChart' + a.PBActivityId + '"></div></div>');
                    }
                }
                $compile($("#evaluationChartWrap").contents())($scope);
            }

            //PbTemplate coach summary
            var initPbTemplateSummary = function () {
                $scope.pbTemplateSummary = {
                    Strength: "",
                    Weakness: "",
                    ActionPlan: "",
                    CoachNotes: ""
                };
            }
            initPbTemplateSummary();

            var getPbTemplateCoachSummary = function (tryoutId) {
                API.get("/ProgramBuilder/GetPbTemplateCoachSummary/" + tryoutId).then(function (data) {
                    initPbTemplateSummary();
                    if (data.Data) {
                        $scope.pbTemplateSummary.Strength = data.Data.Strength;
                        $scope.pbTemplateSummary.Weakness = data.Data.Weakness;
                        $scope.pbTemplateSummary.ActionPlan = data.Data.ActionPlan;
                    }

                   

                    if (isPrintReportSection) {


                        notesDetails(urlData.orgId);

                        if (!valueStorage || valueStorage != 'true' && valueStorage != true) {
                            setTimeout(function () {
                                //window.print();
                                //setTimeout(window.close, 100);
                                localStorage._IsPrintCalled = false;
                            }, 3000);
                        }
                    }

                });
            }


            //pdf export
            $scope.pdfExport = function (orglogo, profileImg, name) {
                console.log(name);
                var downloadBlockUI = blockUI.instances.get('downloadBlockUI');
                var filename = name + "_Activity_report.pdf";
                downloadBlockUI.start('downloading....');
                $http({
                    method: 'POST',
                    cache: false,
                    url: apiURL + "/report/ActivityPerformanceReportDownload",
                    data: { Name: name, HTML: $("#TryOutDetailsReportsBody").html() },
                    responseType: 'arraybuffer',
                    headers: {
                        'Content-Type': 'application/json; charset=utf-8'
                    }

                }).success(function (data, status) {
                    //console.log(data);

                    var contentType = 'application/octet-stream';
                    var success = false;
                    try {

                        if (typeof Blob !== "function") {
                            console.log("Bob !function");
                        }
                        //console.log(data);
                        var blob = new Blob([data], { type: contentType });
                        if (navigator.msSaveBlob)
                            navigator.msSaveBlob(blob, filename);
                        else {
                            // Try using other saveBlob implementations, if available
                            var saveBlob = navigator.webkitSaveBlob || navigator.mozSaveBlob || navigator.saveBlob;
                            if (saveBlob === undefined) throw "Not supported";
                            saveBlob(blob, filename);
                        }
                        downloadBlockUI.stop();
                    } catch (ex) {
                        //console.log("Method failed with the following exception:");
                        //console.log(ex);
                        downloadBlockUI.stop();
                    }
                    if (!success) {

                        var urlCreator = window.URL || window.webkitURL || window.mozURL || window.msURL;
                        if (urlCreator) {
                            // Try to use a download link
                            var link = document.createElement('a');
                            if ('download' in link) {
                                // Try to simulate a click
                                try {
                                    // Prepare a  URL
                                    var blob = new Blob([data], { type: contentType });
                                    var url = urlCreator.createObjectURL(blob);
                                    link.setAttribute('href', url);
                                    // Set the download attribute (Supported in Chrome 14+ / Firefox 20+)
                                    link.setAttribute("download", filename);
                                    // Simulate clicking the download link
                                    var event = document.createEvent('MouseEvents');
                                    event.initMouseEvent('click', true, true, window, 1, 0, 0, 0, 0, false, false, false, false, 0, null);
                                    link.dispatchEvent(event);
                                    success = true;
                                    downloadBlockUI.stop();

                                } catch (ex) {
                                    console.log("Download link method with simulated click failed with the following exception msg:");
                                    console.log(ex);
                                    downloadBlockUI.stop();
                                }
                            }

                            if (!success) {
                                // Fallback to window.location method
                                try {
                                    var blob = new Blob([data.buffer], { type: 'application/zip' })
                                    var url = urlCreator.createObjectURL(blob);
                                    window.location = url;
                                    success = true;
                                    console.log('safari browser does not support download');
                                    var link = document.createElement('link');
                                    link.href = url;
                                    downloadBlockUI.stop();

                                } catch (ex) {
                                    console.log("Download link method with window.location failed with the following exception:");
                                    console.log(ex);
                                    downloadBlockUI.stop();
                                }
                            }
                        }
                    }
                    if (!success) {
                        // Fallback to window.open method
                        console.log("No methods worked for saving the arraybuffer, using last resort window.open");
                        downloadBlockUI.stop();
                        window.open(baseURL, '_blank', '');
                    }
                }).error(function (data, status) {
                    console.log("Request failed with status: " + status);
                    downloadBlockUI.stop();
                });


            }

            $scope.printReport = function () {
                window.open(baseURL + '/user-p#/evalreportPrint?'
                    + '&eventMetaId=' + $scope.eventMetaId
                    + '&userId=' + $scope.reportParams.UserId
                    + '&tryOutId=' + $scope.reportParams.TryoutId
                    + '&eT=' + $scope.eventTitle
                    + '&evtStartDate=' + $scope.reportParams.StartDate
                    + '&orgId=' + currentOrgId
                    , '_blank');
            };




            if (isPrintReportSection) {

                var getPlayerReport = function (eventMetaId, eventTitle, tryoutId, playerId) {
                    $scope.eventMetaId = eventMetaId;
                    $scope.eventTitle = eventTitle;
                    getPlayerDetailsWithActivites(playerId);
                };

                if (urlData) {
                    var eventMetaId = urlData.eventMetaId;
                    var userId = urlData.userId;
                    var tryOutId = urlData.tryOutId;
                    var eventTitle = urlData.eT;
                    var evtStartDate = urlData.evtStartDate;
                    currentTryoutId = tryOutId;

                    $scope.reportParams.StartDate = evtStartDate;
                    $scope.reportParams.EventTitle = eventTitle;
                    getPlayerReport(eventMetaId, eventTitle, tryOutId, userId);
                }

                //if (isPrintReportSection) {
                //    console.log(valueStorage);
                //    if (!valueStorage || valueStorage != 'true' && valueStorage != true) {
                //        setTimeout(function () {
                //            window.print();
                //            setTimeout(window.close, 100);
                //            localStorage._IsPrintCalled = false;
                //        }, 3000);
                //    }
                //}

            }

        }]);

})(angular.module('PlayerModuleSPA'));