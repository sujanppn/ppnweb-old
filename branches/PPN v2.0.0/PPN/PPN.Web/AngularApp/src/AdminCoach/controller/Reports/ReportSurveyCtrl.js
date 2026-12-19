(function (module) {

    module.filter('linebreaks', function () {
        return function (text) {
            return text.replace(/\n/g, "<br>");
        }
    });
    module.controller('ReportSurveyCtrl', ['$scope', 'API', '$compile', '$timeout', 'inform', '$filter',
        function ($scope, API, $compile, $timeout, inform, $filter) {
            document.title = 'Survey Report';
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
                FromDate: moment().subtract(60, "days").format("MM/DD/YYYY"),
                ToDate: moment().format("MM/DD/YYYY"),
                EventMetaId: 0,
                SurveyId: ""
            };
            var initReport = true;
            $scope._showReport = false;
            $scope._showEventFilters = false;
            $scope._lookupInviteeList = [];
            $scope._lookupEventList = [];
            $scope._surveyData = [];
            $scope._surveyTotals = {};
            $scope._selectedInvitees = [];
            $scope.noReportFound = false;
            $scope._selectedSurveyName = "";
            $scope.selectedSurveyId = 0;
            $scope.selectedEventId = 0;
            var handleFilterInviteeStates = function () {
                if (!$scope._selectedInvitees.length) {
                    $scope._showReport = false;
                    $scope._surveyData = [];
                    $scope._surveyTotals = {};
                    $scope.noReportFound = true;
                }
                else {
                    $scope._showReport = true;
                    $scope.noReportFound = false;
                }
            };

            var firstLoadSurveyGrid = false; // set this true if u don't wan't to load grid initially
            $scope.getSurveyEventList = function () {
                firstLoadSurveyGrid = false;
                try {
                    //$scope.surveyGrid.dataSourtce.read();
                    $("#surveyGrid").data('kendoGrid').dataSource.read();
                } catch (e) {
                    console.log(e);
                }
                //var params = {
                //    organizationId: _orgId,
                //    fromDate: $scope.filter.FromDate,
                //    toDate: $scope.filter.ToDate,
                //    timeZoneIdentifier: global.userTimezoneOffset,
                //    seasonId: 0
                //};
                //API.getWithParams("/report/SurveyEventListByFilter", params).then(function (data) {
                //    if (data && data.Data) {
                //        $scope._lookupEventList = data.Data;
                //    }
                //    //handleFilterEventStates();
                //});
            };
            var initSurveyGrid = function () {
                $scope.surveyGrid_kOptions = {
                    dataSource: {
                        schema: {
                            data: function (data) {
                                $scope._lookupEventList = data["SurveyEventList"];
                                setReportSummary();
                                return data["SurveyEventList"] || [];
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
                                var params = {
                                    PageNumber: e.data.page,
                                    PageSize: e.data.pageSize,
                                    Dir: dir,
                                    Field: field,
                                    SearchText: "",
                                    OrganizationId: _orgId,
                                    FromDate: $scope.filter.FromDate,
                                    ToDate: $scope.filter.ToDate,
                                    TimeZoneIdentifier: global.userTimezoneOffset,
                                    SeasonId: 0,
                                    ShowAll: 0,
                                    SurveyId: $scope.filter.SurveyId ? $scope.filter.SurveyId : null
                                };
                                if (!firstLoadSurveyGrid) {
                                    API.getWithParams('/report/SurveyEventListByFilter', params).then(function (data) {
                                        if (data.Data) {
                                            e.success(data["Data"]);
                                        }
                                        else {
                                            e.success({ "Pagination": { TotalRecords: 0 }, "SurveyEventList": [] });
                                        }
                                    }, function (err) {
                                        e.success({ "Pagination": { TotalRecords: 0 }, "SurveyEventList": [] });
                                    });
                                }
                                else {
                                    e.success({ "Pagination": { TotalRecords: 0 }, "SurveyEventList": [] });
                                }
                            }
                        },
                        serverPaging: true,
                        serverSorting: false
                    },
                    rowTemplate: kendo.template($("#surveyGrid_RowTemplate").html()),
                    sortable: false,
                    pageable: {
                        pageSize: 50,
                        pageSizes: [50, 100, 200],
                        refresh: true,
                        messages: {
                            itemsPerPage: ""
                        }
                    },
                    columns: [
                        {
                            title: "Event Date",
                            field: "StartDate",
                            width: 100
                        },
                        {
                            title: "Survey Report",
                            field: "SurverName",
                            width: 150
                        },
                        {
                            title: "Event Title",
                            field: "EventTitle",
                            width: 200
                        },
                        {
                            title: "Compliance",
                            field: "Compliance",
                            width: 60
                        },
                        {
                            title: "Muscle Injuries",
                            field: "MuscleInjuries",
                            width: 60
                        },
                        {
                            title: "Other Injuries",
                            field: "OtherInjuries",
                            width: 60
                        },
                        {
                            title: "Reminder",
                            width: 60
                        }
                    ]
                };
            };
            initSurveyGrid();

            $scope._summary = {};
            var initSummary = function () {
                $scope._summary = {
                    ComplianceSum: 0,
                    TotalInjuries: 0,
                    AvgCompliance: 0
                };
            };

            var setReportSummary = function () {
                initSummary();
                var list = [];
                angular.copy($scope._lookupEventList, list);
                for (var i = 0; i < list.length; i++) {
                    $scope._summary.TotalInjuries += (list[i].MuscleInjuries + list[i].OtherInjuries);
                    $scope._summary.ComplianceSum += list[i].Compliance;
                }
                $scope._summary.AvgCompliance = $filter('number')(($scope._summary.ComplianceSum / list.length), 2).replace(",", "");
            };

            $scope.surveyLookup = [];
            var getSurveyLookup = function () {
                API.get('/Survey/GetSurveyListSelect/' + _orgId + '/0/true').then(function (data) {
                    $scope.surveyLookup = data.Data;
                });
            };
            getSurveyLookup();

            $scope.getSurveyUsageById = function (id) {
                return global.getMatchedPropertyByProperty($scope.surveyLookup, "SurveyId", id, "Usage");
            };

            $scope.sendReminder = function (eventMetaId) {
                if (confirm("Send reminder to players who has not completed survey?")) {
                    API.post('/Survey/SendReminder/', eventMetaId, { ShowSuccessMessage: false }).then(function (data) {
                        inform.add(data.Message[0].Value, { "type": "success", "ttl": 2000, "html": true });
                    });
                }
            };

            $scope.getSurveyInviteeList = function () {
                var eventMetaId = $scope.filter.EventMetaId;
                if (!eventMetaId || eventMetaId === '0') {
                    $scope._lookupInviteeList = [];
                    $scope._selectedSurveyName = "";
                    return;
                }
                var selectedEvent = global.getMatchedPropertyByProperty($scope._lookupEventList, "EventMetaId", eventMetaId, null);
                $scope.selectedSurveyId = selectedEvent.SurveyId;
                $scope._selectedSurveyName = selectedEvent.SurveyName;
                var params = {
                    EventMetaId: eventMetaId,
                    SurveyId: selectedEvent.SurveyId,
                    PageSize: 100,
                    PageNumber: 1,
                    Field: "UserFullName",
                    Dir: "asc",
                    ShowAll: 1
                };
                API.getWithParams('/Survey/GetSurveyUserList', params).then(function (data) {
                    if (data && data.Data) {
                        $scope._lookupInviteeList = data.Data.SurveyUserListModel;
                        $scope._lookupInviteeList = global.addItemIsCheckedAndReturnList($scope._lookupInviteeList);
                        $scope._selectedInvitees = [];
                        handleFilterInviteeStates();
                        selectAllInviteeInitially();
                    }
                });
            }
            var buildHtmlForSurveyFootable = function () {
                var inviteeHtml = "";
                var hideColumnAttr = 'data-hide="phone"';
                if ($scope._selectedInvitees.length > 3) {
                    hideColumnAttr = 'data-hide="all"';
                }
                else if ($scope._selectedInvitees.length > 2) {
                    hideColumnAttr = 'data-hide="phone, tablet"';
                }
                for (var i = 0; i < $scope._selectedInvitees.length; i++) {
                    inviteeHtml += '<th data-sort-ignore="true" ' + hideColumnAttr + '>' + $scope._selectedInvitees[i].UserFullName + '</th>'
                }
                var html =
                    '<table class="footable table table-striped table-bordered" data-page-size="200" id="tblSurveyData">' +
                    '<thead>' +
                    '<tr>' +
                    '<th>Questions</th>' +
                    inviteeHtml +
                    '<th>Totals</th>' +
                    '</tr>' +
                    '</thead>' +
                    '<tbody>' +
                    '<tr ng-repeat="d in _surveyData track by $index" footable-load-directive class="qtn-row">' +
                    '<td>{{d.Question}}</td>' +
                    '<td ng-repeat="a in d.PlayerAnswers track by $index">' +
                    '<span ng-bind-html="a.Answer | linebreaks"></span>' +
                    '<span ng-show="a.BodyParts.length">' +
                    '<span ng-repeat="b in a.BodyParts track by $index">' +
                    '<span>{{b.BodyPart}}</span>' +
                    '<span> ({{b.BodyPainType}} {{b.Severity}})</span>' +
                    '</span>' +
                    '</span>' +
                    '<span ng-show="a.Note"><br/><span>{{a.Note}}</span></span>' +
                    '</td>' +
                    '<td>{{d.Total}}</td>' +
                    '</tr>' +
                    '</tbody>' +
                    '</table>';
                $("#tblSurveyDataWrapper").html("").append(html);
                $compile($("#tblSurveyDataWrapper").contents())($scope);
                $timeout(function () {
                    if (initReport) {
                        $("#tblSurveyData").footable();
                        initReport = false;
                    }
                    $("#tblSurveyData").trigger("footable_redraw");
                }, 500);
            };

            var selectAllInviteeInitially = function () {
                var _selectedInvitees = [];
                var invList = $scope._lookupInviteeList;
                for (var i = 0; i < invList.length; i++) {
                    _selectedInvitees.push({
                        IsChecked: true,
                        SubmittedDate: invList[i].SubmittedDate,
                        UserFullName: invList[i].UserFullName,
                        UserId: invList[i].UserId,
                        UserProfileImage: invList[i].UserProfileImage,
                        UserSurveyId: invList[i].UserSurveyId
                    });
                    $scope._lookupInviteeList[i].IsChecked = true;
                }
                $scope.getSurveyReportOfInvitees(_selectedInvitees);
            };

            $scope.getSurveyReportOfInvitees = function (_selectedInvitees) {

                var eventMetaId = $scope.filter.EventMetaId;
                $scope._selectedInvitees = _selectedInvitees;
                handleFilterInviteeStates();
                if (!eventMetaId || eventMetaId === '0') {
                    return;
                }
                if (!$scope._selectedInvitees.length) {
                    return;
                }
                var playerUserIds = [];
                angular.forEach($scope._selectedInvitees, function (obj, k) {
                    playerUserIds.push(obj.UserId);
                });
                var params = {
                    eventMetaId: eventMetaId,
                    playerUserIds: playerUserIds.toString()
                };
                var config = { ShowLoader: true };
                API.getWithParams('/report/GetSurveyReport', params, config).then(function (data) {
                    if (data && data.Data) {
                        angular.forEach(data.Data.PlayerReports, function (item, key) {
                            var tempList = [];
                            angular.forEach(item.PlayerAnswers, function (itempa, key) {
                                var indx = global.getMatchedIndexByObject(tempList, 'PlayerId', itempa.PlayerId);
                            
                                if (indx === -1) {
                                    tempList.push(itempa);
                                } else {
                                   
                                    tempList[indx].Answer = tempList[indx].Answer + "," + itempa.Answer;
                                }
                            });
                            item.PlayerAnswers = [];
                            item.PlayerAnswers = tempList;
                        });
                        $scope._surveyData = data.Data.PlayerReports;
                      

                        $scope._surveyTotals = data.Data.Totals;
                        buildHtmlForSurveyFootable();
                    }
                });
            };

            $scope._openSurveyReportSlider = function (eventMetaId, eventName) {

                $scope.selectedEventId = eventMetaId;
                $scope.filter.EventMetaId = eventMetaId;

                $scope._selectedEventName = eventName;
                $scope.getSurveyInviteeList();
                global.slideModalShow('#surveyPlayerReportSlider', '.page-header', 'L');
            }
            $scope.surveyPlayerReportSliderCloseBtn = function () {
                global.slideModalShow('#surveyPlayerReportSlider', '.page-header', 'L');
                $('#surveyPlayerReportSlider.popupSlide').removeAttr('size');
                $("#tblSurveyDataWrapper").html("");
            };
            $scope.surveyPlayerReportSliderCompExp = function () {
                global.slideModalMinMax('#surveyPlayerReportSlider', '.page-header');
            };
            $scope.printSurveyReport = function () {
                $('#tblSurveyData').trigger('footable_expand_all');
                $timeout(function () {
                    window.print();
                }, 500);
            };

            $scope.printPreviewSurveyReport = function () {
                //alert('here');

                var selectedPlayers = '';
                var temp = [];

                angular.forEach($scope._selectedInvitees, function (item, key) {
                    if (item.IsChecked) {
                        temp.push(item.UserId);
                    }
                })

                selectedPlayers = temp.toString();
                var url = baseURL + '/admin-c#/reportsurveyprint?evid=' + $scope.selectedEventId + '&sname=' + $scope._selectedSurveyName + '&surveyid=' + $scope.selectedSurveyId + '&splayers=' + selectedPlayers + '&sen=' + $scope._selectedEventName;
                var win = window.open(url);
                win.focus();
                //location.assign(url);
            };

            $scope._viewQuestions = function (evt) {
                $scope.$broadcast('OpenSurveyForm',
                    {
                        SurveyId: evt.SurveyId,
                        EventMetaId: evt.EventMetaId,
                        EventTitle: evt.EventName,
                        IsReadOnly: true
                    });
            };

            $scope._viewQuestionsOnly = function (evt) {
                $scope.$broadcast('OpenSurveyForm',
                    {
                        SurveyId: evt.SurveyId,
                        EventMetaId: null,
                        EventTitle: '',
                        IsReadOnly: true
                    });
            };

            $scope._openSurveyListSlider = function () {

                $scope.surveyLookupAll = [];
                API.get('/Survey/GetSurveyListSelect/' + _orgId + '/0').then(function (data) {
                    $scope.surveyLookupAll = data.Data;
                });

                global.slideModalShow('#orgSurveyListSlider', '.page-header', 'S');
            };

            $scope.orgSurveyListSliderCloseBtn = function () {
                global.slideModalShow('#orgSurveyListSlider', '.page-header', 'S');
                $('#orgSurveyListSlider.popupSlide').removeAttr('size');
            };
            
            $scope.orgSurveyListSliderCompExp = function () {
                global.slideModalMinMax('#orgSurveyListSlider', '.page-header');
            };

        }]);

})(angular.module('AdminCoachModuleSPA'));