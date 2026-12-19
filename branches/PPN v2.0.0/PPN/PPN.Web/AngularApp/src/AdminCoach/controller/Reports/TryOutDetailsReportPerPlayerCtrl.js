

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

    module.controller('TryOutDetailsReportPerPlayerCtrl', ['$scope', 'API', '$http', '$rootScope', '$timeout', '$compile', 'localStorageService', 'blockUI', '$location', '$timeout',
        function ($scope, API, $http, $rootScope, $timeout, $compile, localStorageService, blockUI, $location, $timeout) {

            var isPrintReportSection = false;

            var currentPlayerInfo = {};
            $scope.eventMetaId = '';
            var currentTryOutId = 0;

            $scope.playerInfoWithADModel = {};


            var _orgId = 0;
            if (localStorage._OrgId && localStorage._OrgId !== '0') {
                _orgId = localStorage._OrgId;
            }

            $scope.defaultImg = '';
            $scope.defaultImg = baseURL + '/Content/images/dummy-profile-img.png';

            $scope.orgName = localStorageService.getCurrentOrg().OrganizationName;
            $scope.orgLogo = localStorage._OrgLogo ? apiBaseURL + localStorage._OrgLogo : baseURL + "/Content/images/logo.png";
            $scope.eventStartDate = "";

            $scope._isPrintGraph = true;

            var urlData = $location.search();
            if (window.location.href.indexOf('tryreportperplayerprint') > -1) {
                isPrintReportSection = true;
            }


            var valueStorage = localStorage._IsPrintCalled;
            if (isPrintReportSection) {
                localStorage._IsPrintCalled = true;
            }

            $scope.eventTitlePrint = "";
            $scope.isGraphPrint =false;

            var currentEventTitle = "";

            $scope._currentActivityOrder = [];
            $scope.organizatoinRatingList = [];

            $scope._isShowNoteSection = false;



            $rootScope.getCurrentPlayer = function (currentPlayerData, evtStartDate, eventTitle, _activityOrderList) {
                localStorage._IsPrintCalled = false;
                $scope._currentActivityOrder = [];
                $scope._currentActivityOrder = _activityOrderList;
                currentPlayerInfo = currentPlayerData;
                $scope.eventTitlePrint = eventTitle;
                currentEventTitle = eventTitle;
                $scope.eventStartDate = evtStartDate;
                $scope.eventMetaId = $scope.$parent.eventMetaId;
                getPlayerDetailsWithActivites(currentPlayerInfo.UserId);
                getProgramReportOfPlayer($scope.eventMetaId, currentPlayerData.UserId);
                getPbTemplateCoachSummary(currentPlayerData.TryoutId);

            };

            var notesDetails = function () {
                API.get('/OrgSettings/GetOrgEvaluationScoreSettings/' + _orgId).then(function (data) {
                    $scope.organizatoinRatingList = [];
                    if (data && data.ScoreColorList.length > 0) {
                        $scope.organizatoinRatingList = data.ScoreColorList;

                       
                        angular.forEach($scope.organizatoinRatingList, function (item, key) {

                            if (item.EvaluationDescription) {
                                $scope._isShowNoteSection = true;
                            }

                        })
                    }
                });
            };
            $timeout(function () {
                notesDetails();
            }, 500);

            var getPlayerDetailsWithActivites = function (playerId) {

                API.get('/orgplayer/PlayerDetailsofTryout/' + $scope.eventMetaId + '/' + playerId, { ShowLoader: true }).then(function (data) {

                    $scope.playerInfoWithADModel = data.Data;

                    $scope.playerInfoWithADModel.ProfileImage = $scope.playerInfoWithADModel.ProfileImage + global.getMillisecondQueryString();
                   
                    var orderedActivityList = [];
                    var list = $scope.playerInfoWithADModel.ActivityMeasurements;

                    angular.forEach($scope._currentActivityOrder, function (item, key) {
                        var model = global.getMatchedPropertyByProperty(list, "ActivityId", item);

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

                        orderedActivityList.push(model);
                    });

                    $scope.playerInfoWithADModel.ActivityMeasurements = [];

                    $scope.playerInfoWithADModel.ActivityMeasurements = orderedActivityList;

                    global.slideModalShow('#TryOutDetailsReports', '.page-header', 'M');

                    $timeout(function () {
                        $('.grid').isotope({
                            itemSelector: '.grid-item',
                            percentPosition: true,
                            masonry: {
                                columnWidth: '.grid-sizer'
                            }
                        });
                    }, 2000);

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

                    var orderedActivityList = [];
                    var list = $scope._programReportOfPlayer.Activitys;
                    angular.forEach($scope._currentActivityOrder, function (item, key) {
                        var model = global.getMatchedPropertyByProperty(list, "PBActivityId", item);

                        orderedActivityList.push(model);
                    });
                    $scope._programReportOfPlayer.Activitys = [];
                    $scope._programReportOfPlayer.Activitys = orderedActivityList;

                    renderChart();
                    if (isPrintReportSection) {
                        getPbTemplateCoachSummary(currentTryOutId);
                    }

                });
            }

            var renderChart = function () {

                var activityData = $scope._programReportOfPlayer.Activitys;

                var activityValues = $scope._programReportOfPlayer.Values;
                $scope.chartOptions = {};
                $("#evaluationChartWrap").html("");
                var _measuredValue = "";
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
                        //var max = a.MaxValue1 ? (a.MaxValue1 + Math.round(a.MaxValue1 / 10)) : 1;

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
                        $scope.pbTemplateSummary.CoachNotes = data.Data.CoachNotes;


                    }

                    if (isPrintReportSection) {

                        if (!valueStorage || valueStorage != 'true' && valueStorage != true) {
                            setTimeout(function () {
                                window.print();
                                setTimeout(window.close, 100);
                                localStorage._IsPrintCalled = false;
                            }, 3000);
                        }
                    }
                });
            }





            //pdf export

            if (!isPrintReportSection) {
                $scope.pdfExport = function (orglogo, profileImg, name) {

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


                        var contentType = 'application/octet-stream';
                        var success = false;
                        try {

                            if (typeof Blob !== "function") {
                                console.log("Bob !function");
                            }
                            console.log(data);
                            var blob = new Blob([data], { type: contentType });
                            if (navigator.msSaveBlob)
                                navigator.msSaveBlob(blob, filename);
                            else {
                                // Try using other saveBlob implementations, if available
                                var saveBlob = navigator.webkitSaveBlob || navigator.mozSaveBlob || navigator.saveBlob;
                                if (saveBlob === undefined) throw "Not supported";
                                saveBlob(blob, filename);

                            }
                            $timeout(function () {
                                // Stop the block after some async operation.
                                downloadBlockUI.stop();
                            }, 1000);

                        } catch (ex) {
                            //console.log("Method failed with the following exception:");
                            //console.log(ex);
                            $timeout(function () {
                                // Stop the block after some async operation.
                                downloadBlockUI.stop();
                            }, 1000);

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
                                        $timeout(function () {
                                            // Stop the block after some async operation.
                                            downloadBlockUI.stop();
                                        }, 1000);

                                    } catch (ex) {
                                        console.log("Download link method with simulated click failed with the following exception msg:");
                                        console.log(ex);
                                        $timeout(function () {
                                            // Stop the block after some async operation.
                                            downloadBlockUI.stop();
                                        }, 1000);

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
                                        $timeout(function () {
                                            // Stop the block after some async operation.
                                            downloadBlockUI.stop();
                                        }, 1000);

                                    } catch (ex) {
                                        console.log("Download link method with window.location failed with the following exception:");
                                        console.log(ex);
                                        $timeout(function () {
                                            // Stop the block after some async operation.
                                            downloadBlockUI.stop();
                                        }, 1000);
                                    }
                                }
                            }
                        }
                        if (!success) {
                            // Fallback to window.open method
                            console.log("No methods worked for saving the arraybuffer, using last resort window.open");
                            $timeout(function () {
                                // Stop the block after some async operation.
                                downloadBlockUI.stop();
                            }, 1000);
                            window.open(baseURL, '_blank', '');
                        }
                    }).error(function (data, status) {
                        console.log("Request failed with status: " + status);
                        $timeout(function () {
                            // Stop the block after some async operation.
                            downloadBlockUI.stop();
                        }, 1000);

                    });

                    return;

                    if (orglogo || profileImg) {

                        if (orglogo) {
                            API.getWithParams("/Values/GetBase64FromImageFromPath", { id: orglogo }).then(function (data) {
                                document.getElementById('tryOutDetailsReportsOrgLogo')
                                    .setAttribute(
                                        'src', 'data:image/png;base64,' + data
                                    );
                                if (!profileImg) {
                                    pdfExportDownload(name);
                                    return;
                                }
                                API.getWithParams("/Values/GetBase64FromImageFromPath", { id: profileImg }).then(function (data) {

                                    document.getElementById('tryOutDetailsReportsProfileImage')
                                        .setAttribute(
                                            'src', 'data:image/png;base64,' + data);
                                    pdfExportDownload(name);
                                    return;
                                });

                            });

                        }
                        else {
                            API.getWithParams("/Values/GetBase64FromImageFromPath", { id: profileImg }).then(function (data) {

                                document.getElementById('tryOutDetailsReportsProfileImage')
                                    .setAttribute(
                                        'src', 'data:image/png;base64,' + data
                                    );

                                pdfExportDownload(name);
                            });
                        }

                    } else {

                        pdfExportDownload(name);
                    }
                }

                var pdfExportDownload = function (name) {
                    // Convert the DOM element to a drawing using kendo.drawing.drawDOM
                    try {
                        kendo.drawing.drawDOM("#TryoutDetailReportPdf", { paperSize: "A4", margin: "1cm", scale: 0.8 })
                            .then(function (group) {
                                kendo.drawing.pdf.saveAs(group, name + "PlayerReport.pdf");
                            });
                    } catch (e) {

                    }
                };
            }

            $scope.printDiv = function (printtable) {
                window.open(baseURL + '/admin-c#/tryreportperplayerprint?'
                    + 'eventStDt=' + $scope.eventStartDate
                    + '&eventMetaId=' + $scope.eventMetaId
                    + '&userId=' + currentPlayerInfo.UserId
                    + '&tryOutId=' + currentPlayerInfo.TryoutId
                    + '&eT=' + currentEventTitle
                    + '&od=' + $scope._currentActivityOrder
                    + '&isGrapth=' + $scope._isPrintGraph
                    , '_blank');
            };

            $scope.getIsPrintFlagEnable = function (flag) {
                $scope._isPrintGraph = flag;
            };

            if (isPrintReportSection) {

                var getCurrentPlayer = function (eventStartDate, eventMetaId, userId, tryoutId) {
                    $scope.eventStartDate = eventStartDate;
                    $scope.eventMetaId = eventMetaId;
                    currentTryOutId = tryoutId;
                    getPlayerDetailsWithActivites(userId);
                    // getProgramReportOfPlayer($scope.eventMetaId, userId);
                    // getPbTemplateCoachSummary(tryoutId);

                };

                if (urlData) {

                    var eventStartData = urlData.eventStDt;
                    var eventMetaId = urlData.eventMetaId;
                    var userId = urlData.userId;
                    var tryOutId = urlData.tryOutId;

                    var activityOrder = urlData.od.toString();
                    var isGrapthPrint = urlData.isGrapth;

                    $scope._currentActivityOrder = activityOrder.split(',');

                    $scope.eventTitlePrint = urlData.eT;
                    console.log($scope.eventTitlePrint);
                    if (isGrapthPrint == true || isGrapthPrint == 'true') {
                        $scope.isGraphPrint = true;
                    } else {
                        $scope.isGraphPrint = false;
                    }

                    getCurrentPlayer(eventStartData, eventMetaId, userId, tryOutId);
                }

                //if (isPrintReportSection) {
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


})(angular.module('AdminCoachModuleSPA'));