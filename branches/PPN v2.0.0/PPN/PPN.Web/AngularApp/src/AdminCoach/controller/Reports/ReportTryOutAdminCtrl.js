
(function (module) {

	function hexToRgb(hex) {
		var shorthandRegex = /^#?([a-f\d])([a-f\d])([a-f\d])$/i;
		hex = hex.replace(shorthandRegex, function (m, r, g, b) {
			return r + r + g + g + b + b;
		});

		var result = /^#?([a-f\d]{2})([a-f\d]{2})([a-f\d]{2})$/i.exec(hex);
		return result ? {
			r: parseInt(result[1], 16),
			g: parseInt(result[2], 16),
			b: parseInt(result[3], 16)
		} : null;
	}

    module.controller('ReportTryOutAdminCtrl', ['$scope', 'API', 'dialogService', '$location', 'blockUI', '$timeout', '$compile',
        function ($scope, API, dialogService, $location, blockUI, $timeout, $compile) {

            document.title = "Tryout Report";
            var _orgId = 0;
            $scope._org = {
                Name: "",
                Logo: ""
            };

            $scope.eventLocation = '';

            if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                _orgId = localStorage['_OrgId'];
                var org = global.getMatchedPropertyByProperty(JSON.parse(localStorage._Roles)['ROLELIST'], 'OrganizationId', _orgId, null);
                if (org !== null) {
                    $scope._org.Name = org.OrganizationName;

                    //org.OrganiztionLogo = org.OrganiztionLogo.replace("jpg","JPEG")

                    $scope._org.Logo = window.apiBaseURL + org.OrganiztionLogo;
                }
            }

            $scope._currentProgramTemplateId = 0;
            var _tryoutReportPlayers = null;
            var date = new Date();
            var currentDate = (date.getMonth() + 1) + '/' + date.getDate() + '/' + date.getFullYear();

            var d = new Date(); // today!
            var x = 30; // go back 30 days!
            d.setDate(d.getDate() - x);

            var startdate = (d.getMonth() + 1) + '/' + d.getDate() + '/' + d.getFullYear();

            $scope.FilterModel = {
                SearchText: '',
                StartDate: startdate,
                EndDate: currentDate,
                ShowEvaluationPoint: false,
                OrganizationId: localStorage._orgId
            };

            //Coach Roles in Org
            var roleList = JSON.parse(localStorage['_Roles'])['ROLELIST'];
            var curOrg = global.getMatchedPropertyByProperty(roleList, 'OrganizationId', _orgId, null);
            
            $scope.isOrgOwner = curOrg["IsOrganizationOwner"];
            $scope.coachRoleName = curOrg["RoleName"];

            if ($scope.coachRoleName == "Org_Admin" || $scope.isOrgOwner == "true") {
                $scope.showOrgDropDown = true;
            }
            else {
                $scope.showOrgDropDown = false;
            }

            $scope.isParentOrg = localStorage['_IsParentOrg'];

            var GetListOfSubOrganization = function () {
                API.get('/Organization/All/' + _orgId).then(function (data) {
                  
                    if (data && data['Data']) {
                        $scope.listOfOrg = data['Data'];
                        if (data['Data'].length) {
                            $scope._selectedOrg = localStorage._OrgId;
                        }
                    }
                });
            }; GetListOfSubOrganization();

            var getTyoOutReportGridOptions = function () {

                $scope.tryOutReportGridOptions = {
                    dataSource: {
                        schema: {
                            data: function (data) {
                                return data["TryoutReportModel"];
                            },
                            total: function (data) {

                                try {
                                    return data["Pagination"].TotalRecords;
                                } catch (e) {
                                    console.log(e);
                                    return 0;
                                }

                            }
                        },
                        transport: {
                            read: function (e) {
                                var dir = "asc";
                                var field = "EventTitle";
                                if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                    field = e.data.sort[0].field;
                                    dir = e.data.sort[0].dir;
                                }

                                var filterOptions = {
                                    OrganizationId: $scope.FilterModel.OrganizationId ? $scope.FilterModel.OrganizationId : _orgId,
                                    PageNumber: e.data.page,
                                    PageSize: e.data.pageSize,
                                    Dir: dir,
                                    Field: field,
                                    SearchText: $scope.FilterModel.SearchText,
                                    StartDate: $scope.FilterModel.StartDate,
                                    EndDate: $scope.FilterModel.EndDate,
                                    TimeZoneIdentifier: global.userTimezoneOffset
                                };

                                API.getWithParams('/report/TryoutReportGet', filterOptions, { ShowLoader: true }).then(function (data) {

                                    data = data.Data;
                                    if (data !== undefined && data !== null) {
                                        e.success(data);
                                    }
                                    else {
                                        e.success({ "Pagination": { TotalRecords: 0 }, "TryoutReportModel": [] });
                                    }
                                }, function (err) {
                                    e.success({ "Pagination": { TotalRecords: 0 }, "TryoutReportModel": [] });
                                });
                            }
                        },
                        pageSize: 20,
                        serverPaging: true,
                        serverSorting: true
                    },
                    pageable: {
                        pageSize: 20,
                        pageSizes: [20, 50, 100],
                        refresh: true,
                        messages: {
                            itemsPerPage: ""
                        }
                    },
                    sortable: true,
                    groupable: false,
                    pageSize: 20,
                    columns: [

                        { field: "EventTitle", title: "Title", width: 200 },
                        { field: "StartDate", title: "Event Date", width: 100 },
                        { field: "Location", title: "Location", width: 250 }

                    ],
                    rowTemplate: function (dataItem) {
                        var template = "<tr>" +
                            "<td ng-click='getPlayerList(dataItem)'><a href='javascript:void(0)'>{{dataItem.EventTitle}}</a></td>" +
                            "<td>{{dataItem.StartDate | date:'MM/dd/yyyy' : 'UTC'}}</td>" +
                            "<td>{{dataItem.Location}}</td>" +
                            "</tr>";
                        return template;
                    }
                };
            };

            var reloadTryOutReportGrid = function () {

                try { $scope.tryOutReportGridName.dataSource.read(); } catch (ex) { }
            }

            var getReportData = function () {
                getTyoOutReportGridOptions();
            };
            getReportData();


            $scope.reloadtryOutReportGrid = function () {
                try { $scope.tryOutReportGridName.dataSource.read(); } catch (ex) { }
                // reloadTryOutReportGrid();
            }


            //***********Player List Report Section*********************//

            $scope.eventMetaId = 0;
            var fcll = 0;
            $scope._lookupActivity = [];
            $scope.filterByActivities = [];
            var playerGridColumns = [];
            var filteredActivityIds = [];
            $scope._showllAllPlayerFlag = false;
            $scope._pbActivityOrderList = [];

            var initPlayerGridColumns = function () {
                playerGridColumns = [
                    { field: "PlayerName", title: "Player", width: 150, id: "Player" },
                    { field: "BirthDate", title: "Birth Date", width: 80, id: "BirthDate" },
                    { field: "GradYear", title: "Grad Year", width: 35, id: "GradYear" },
                    { field: "UserEmail", title: "Email", width: 180, id: "Email" },
                    { field: "PhoneNumber", title: "Phone", width: 100, id: "Phone" }
                ];
            }
            initPlayerGridColumns();

            var tryOutRptPlayerGridOptionsInit = function () {
                $scope.tryOutRptPlayerGridOptions = {
                    //toolbar: ["excel"],
                    //excel: {
                    //    fileName: "TryoutReport.xlsx",
                    //    allPages: true
                    //},
                    //excelExport: function (e) {
                    //    var sheet = e.workbook.sheets[0];
                    //    for (var i = 0; i < sheet.rows.length; i++) {
                    //        sheet.rows[i].cells.reverse();
                    //        for (var ci = 0; ci < sheet.rows[i].cells.length; ci++) {
                    //            sheet.rows[i].cells[ci].hAlign = "right";
                    //        }
                    //    }
                    //},
                    dataSource: {
                        schema: {
                            data: function (data) {
                                return data["TryoutReportPlayers"];
                            },
                            total: function (data) {
                                //return data["Pagination"].TotalRecords;
                                return data["TryoutReportPlayers"] ? data["TryoutReportPlayers"].length : 0;
                            }
                        },
                        transport: {
                            read: function (e) {

                                filteredActivityIds = [];
                                if (!$scope.eventMetaId || !$scope.filterByActivities.length) {
                                    e.success({ "Pagination": { TotalRecords: 0 }, "TryoutReportPlayers": [] });
                                    return;
                                }
                                else {
                                    for (var i = 0; i < $scope.filterByActivities.length; i++) {
                                        filteredActivityIds.push($scope.filterByActivities[i].PBActivityId);
                                    }
                                }

                                var dir = "";
                                var field = "";
                                if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                    field = e.data.sort[0].field;
                                    dir = e.data.sort[0].dir;
                                }

                                var filterOptions = {
                                    EventMetaId: $scope.eventMetaId,
                                    ActivityIds: filteredActivityIds.toString(),
                                    Page: e.data.page,
                                    PageSize: e.data.pageSize,
                                    Dir: dir,
                                    Field: field,
                                    ShowAllPlayer: $scope._showllAllPlayerFlag,
                                    ShowAll: 1
                                };

                                API.getWithParams('/report/TryoutReportPlayerGet', filterOptions, { ShowLoader: true }).then(function (data) {

                                    // data = data.Data;

                                    //data=  { "MsgCode": null, "IsError": false, "Message": [{ "Key": "", "Value": "Success" }], "Data": { "TryoutReportPlayers": [{ "UserId": 335, "TryoutId": 14705, "PlayerName": "Michael88 Jordan pr 123456", "BirthDate": "1992-11-22T00:00:00.000Z", "ProfileImage": null, "UserEmail": "abc@asdf1.com", "Height": 81, "HeightInFeet": null, "HeightInInch": null, "Weight": 298.0, "WeightUnit": null, "GradYear": 2018, "PhoneNumber": "1234567890", "Attendance": "Yes", "StatusName": "New", "AverageScore": null, "AverageRanking": 1, "OrganizationName": null, "OrganizationLogo": null, "ActivityMeasurements": [{ "ActivityId": 131, "ActivityName": "2nd to Home", "DefaultRankingMeasurement": "1", "MeasuredValueList": { "MeasuredValue": 25.0, "MeasuredValue2": 0.0, "MeasuredValue3": 0.0, "EvaluationPoint": 0.0, "ActivityRank": 1, "ActivityRank2": 0, "ActivityRank3": 0 } }, { "ActivityId": 210, "ActivityName": "Act", "DefaultRankingMeasurement": "3", "MeasuredValueList": { "MeasuredValue": 0.0, "MeasuredValue2": 2.0, "MeasuredValue3": 20.0, "EvaluationPoint": 0.0, "ActivityRank": 1, "ActivityRank2": 1, "ActivityRank3": 3 } }, { "ActivityId": 1234, "ActivityName": "Allow Negative Value", "DefaultRankingMeasurement": "1", "MeasuredValueList": { "MeasuredValue": 33.0, "MeasuredValue2": 66.0, "MeasuredValue3": 0.0, "EvaluationPoint": 0.0, "ActivityRank": 1, "ActivityRank2": 1, "ActivityRank3": 0 } }] }], "Pagination": null } }

                                    data = data.Data;

                                    if (data) {
                                        e.success(restructureReportData(data));
                                    }
                                    else {
                                        e.success({ "Pagination": { TotalRecords: 0 }, "TryoutReportPlayers": [] });
                                    }

                                });
                            }
                        },
                        pageSize: 50,
                        serverPaging: false,
                        serverSorting: false
                    },
                    pageable: {
                        pageSize: 50,
                        pageSizes: [50, 200, 500, 1000],
                        refresh: true,
                        messages: {
                            itemsPerPage: ""
                        }
                    },
                    scrollable: true,
                    sortable: true,
                    groupable: false,
                    pageSize: 20,
                    columns: playerGridColumns,
                    rowTemplate: function (dataItem) {

                        var template = "<tr>" +
                            "<td class='cursorPointer' ng-click='getCurrentPlayer(dataItem, startDateOnPlayer,eventTitle,_pbActivityOrderList)'><a href='javascript:void(0)'>{{dataItem.PlayerName}}</a></td>" +
                            "<td>{{dataItem.BirthDate | date: 'MM/dd/yyyy' : 'UTC'}}</td>" +
                            "<td>{{dataItem.GradYear}}</td>" +
                            "<td>{{dataItem.UserEmail}}</td>" +
                            "<td>{{dataItem.PhoneNumber | phoneNumber}}</td>";


                        var dt = null;

                        for (var i = 0; i < $scope.filterByActivities.length; i++) {

                            dt = global.getMatchedPropertyByProperty(dataItem.ActivityMeasurements, 'ActivityId', $scope.filterByActivities[i].PBActivityId, null);

                            // console.log('dt');
                            // console.log(JSON.stringify(dt));

                            //var _activityRank = '';
                            //var _measuredValue = '';

                            //if (dt.DefaultRankingMeasurement == 1 || dt.DefaultRankingMeasurement == '1') {
                            //    _activityRank = dt.MeasuredValueList.ActivityRank;
                            //    _measuredValue = dt.MeasuredValueList.MeasuredValue;
                            //}
                            //if (dt.DefaultRankingMeasurement == 2 || dt.DefaultRankingMeasurement == '2') {
                            //    _activityRank = dt.MeasuredValueList.ActivityRank2;
                            //    _measuredValue = dt.MeasuredValueList.MeasuredValue2;
                            //}
                            //if (dt.DefaultRankingMeasurement == 3 || dt.DefaultRankingMeasurement == '3') {
                            //    _activityRank = dt.MeasuredValueList.ActivityRank3;
                            //    _measuredValue = dt.MeasuredValueList.MeasuredValue3;
                            //}

                            if (dt !== null) {
                                //template += "<td>" + ($scope.FilterModel.ShowEvaluationPoint === true ? dt.MeasuredValueList.EvaluationPoint : dt.MeasuredValueList.MeasuredValue) + "</td>";
                                template += "<td>" + dt.MeasuredValue + "</td>";

                                if (dt.EvaluationPoint && dt.EvaluationPoint >= 0) {
                                    //  var color = dt.ColorCode;
                                    if (dt.ColorCode && dt.ColorCode != "") {
                                        template += "<td style='background-color:" + dt.ColorCode + ";color:white;'>" + dt.EvaluationPoint + "</td>";
                                    } else {
                                        template += "<td>" + dt.EvaluationPoint + "</td>";
                                    }
                                } else {
                                    template += "<td>" + dt.EvaluationPoint + "</td>";
                                }

                                template += "<td>" + dt.ActivityRank + "</td>";
                            }
                            else {
                                template += "<td></td>";
                                template += "<td></td>";
                                template += "<td></td>";
                            }
                            dt = null;
                        }

                        //background - color': '#F3F3F3

                        template += "<td>{{dataItem.AverageRanking}}</td>" +
                            "</tr>";

                        return template;
                    }
                };
            }

            var generatePlayerGridColumns = function () {
                initPlayerGridColumns();
                var title = "";
                for (var i = 0; i < $scope.filterByActivities.length; i++) {
                    title = $scope.filterByActivities[i].ActivityName;
                    if ($scope.filterByActivities[i].MeasurementUnit) {
                        title += " (" + $scope.filterByActivities[i].MeasurementUnit + ")";
                    }
                    playerGridColumns.push({
                        id: $scope.filterByActivities[i].ActivityName.split(' ').join(''),
                        field: getActivityColumnName($scope.filterByActivities[i].ActivityName),
                        title: title,
                        width: 65,
                        sort: true
                    });
                    playerGridColumns.push({
                        id: $scope.filterByActivities[i].ActivityName.split(' ').join('') + "_EvalScore",
                        field: getEvalScoreColumnName($scope.filterByActivities[i].ActivityName),
                        title: "Score",
                        width: 33,
                        sort: true
                    });
                    playerGridColumns.push({
                        id: $scope.filterByActivities[i].ActivityName.split(' ').join('') + "_Rank",
                        field: getActivityRankColumnName($scope.filterByActivities[i].ActivityName),
                        title: "Rank",
                        width: 33,
                        sort: true
                    });
                }

                playerGridColumns.push({
                    id: "OverallRank",
                    field: "AverageRanking",
                    title: "Overall Rank",
                    sort: false,
                    width: 42
                });

                tryOutRptPlayerGridOptionsInit();

                var gridHtml =
                    '<div class="table-responsive gridTable">' +
                    '<div class="maingrid" kendo-grid="tryoutReportGrid" k-options="tryOutRptPlayerGridOptions"></div>' +
                    '</div>';

                var elem = $("#tryoutPlayerGridWrapper");
                elem.html('').append(gridHtml);
                $compile(elem.contents())($scope);
            };

            var getActivityColumnName = function (activityName) {
                return "Col_" + activityName.split(" ").join("") + "_m1";
            }

            var getActivityRankColumnName = function (activityName) {
                return "Col_" + activityName.split(" ").join("") + "_m1_rank";
            }

            var getEvalScoreColumnName = function (activityName) {
                return "Col_" + activityName.split(" ").join("") + "_evalscore";
            }

            var restructureReportData = function (data) {
                var tryoutReportPlayers = data.TryoutReportPlayers;
                delete tryoutReportPlayers["ActivityMeasurements"];

                var measurement, actName = "", rankName = "", evalScoreName = "";

                for (var i = 0; i < data.TryoutReportPlayers.length; i++) {

                    for (var j = 0; j < data.TryoutReportPlayers[i].ActivityMeasurements.length; j++) {

                        measurement = data.TryoutReportPlayers[i].ActivityMeasurements[j];

                        //console.log('measurement');
                        //console.log(JSON.stringify(measurement));

                        actName = getActivityColumnName(measurement.ActivityName);
                        rankName = getActivityRankColumnName(measurement.ActivityName);
                        evalScoreName = getEvalScoreColumnName(measurement.ActivityName);

                        //  try {


                        //tryoutReportPlayers[i][actName] = measurement.MeasuredValueList.MeasuredValue;
                        //tryoutReportPlayers[i][evalScoreName] = measurement.MeasuredValueList.EvaluationPoint;
                        //tryoutReportPlayers[i][rankName] = measurement.MeasuredValueList.ActivityRank;

                        tryoutReportPlayers[i][actName] = measurement.MeasuredValue;
                        tryoutReportPlayers[i][evalScoreName] = measurement.EvaluationPoint;
                        tryoutReportPlayers[i][rankName] = measurement.ActivityRank;

                        // } catch (e) { }

                    }

                }

                return { "Pagination": data.Pagination, "TryoutReportPlayers": tryoutReportPlayers };

            }

            $scope.getPlayerList = function (eventInfo) {

                $scope.eventMetaId = eventInfo.EventMetaId;
                $scope.eventTitle = eventInfo.EventTitle;
                $scope.startDateOnPlayer = eventInfo.StartDate;
                $scope.eventLocation = eventInfo.Location;

                $scope._currentProgramTemplateId = eventInfo.ProgramTemplateId;

                if (!eventInfo.ProgramTemplateId) {
                    alert('Program template not assigned !');
                    return;
                }
                else {
                    getActivityLookupByTemplateId(eventInfo.ProgramTemplateId);
                    global.slideModalShow('#TryOutRptPlayerLst', '.page-header', 'L');
                }

            }

            $scope._reloadTryOutRptPlayerLstGrid = function () {
                $scope._pbActivityOrderList = [];
                angular.forEach($scope.filterByActivities, function (item, key) {
                    $scope._pbActivityOrderList.push(item.PBActivityId);
                });
                generatePlayerGridColumns();
            }

            var getActivityLookupByTemplateId = function (pbTemplateId) {

                $scope._lookupActivity = [];
                $scope.filterByActivities = [];
                $scope._pbActivityOrderList = [];
                API.get('/activitybuilder/GetActivityDetailsByPBTemplateId/' + pbTemplateId, { ShowLoader: true }).then(function (data) {

                    var tempArray = [];
                    tempArray = data.Data;

                    if (tempArray.length) {

                        for (var i = 0; i < tempArray.length; i++) {

                            var _pbActivityId = global.getMatchedPropertyByProperty($scope._lookupActivity, "PBActivityId", tempArray[i].PBActivityId, "PBActivityId");

                            if (!_pbActivityId) {
                                $scope._lookupActivity.push(tempArray[i]);
                            }

                        }
                    }

                    for (var i = 0; i < $scope._lookupActivity.length; i++) {

                        $scope._lookupActivity[i].IsChecked = true;
                    }

                    $scope.filterByActivities = $scope._lookupActivity;

                    angular.forEach($scope.filterByActivities, function (item, key) {
                        $scope._pbActivityOrderList.push(item.PBActivityId);
                    });

                    //console.log(JSON.stringify($scope.filterByActivities));

                    generatePlayerGridColumns();

                });

            };

            var generatePdfForTryoutPlayerData = function (tryoutData) {

                var rowArryList = [];
                var upTo = 0;
                if ($scope.filterByActivities.length) {
                    upTo = (($scope.filterByActivities.length * 3) + 3);
                    for (var r = 3; r <= upTo; r++) {
                        if (rowArryList.length) {
                            var v = rowArryList[rowArryList.length - 1];
                            v += 3;
                            r = v;
                            rowArryList.push(v);
                        } else {
                            rowArryList.push(6);
                        }
                    }
                }

                // column header
                var columns = [];
                for (var i = 0; i < playerGridColumns.length; i++) {
                    columns.push({
                        title: playerGridColumns[i].title,
                        dataKey: playerGridColumns[i].id
                    });
                }

                // tryout player data
                var rows = [];
                var row = null;
                var colStyles = null;
                var dt = null;
                var tempActivityIdString = "";

                for (var i = 0; i < tryoutData.length; i++) {

                    row = {
                        "Player": tryoutData[i].PlayerName,
                        "BirthDate": (tryoutData[i].BirthDate) ? moment.utc(tryoutData[i].BirthDate).format("MM/DD/YYYY") : "",
                        "GradYear": (tryoutData[i].GradYear) ? tryoutData[i].GradYear : "",
                        "Email": (tryoutData[i].UserEmail) ? tryoutData[i].UserEmail : "",
                        "Phone": (tryoutData[i].PhoneNumber) ? global.getFormattedPhoneNumber(tryoutData[i].PhoneNumber) : "",
                        "OverallRank": (tryoutData[i].AverageRanking !== null) ? tryoutData[i].AverageRanking : ""
                    };
                    if (i === 0) {
                        colStyles = {
                            Player: { columnWidth: 80 },
                            BirthDate: { columnWidth: 50 },
                            GradYear: { columnWidth: 35 },
                            Email: { columnWidth: 120 },
                            Phone: { columnWidth: 60 },
                            OverallRank: { columnWidth: 38 }
                        };
                    }

                    for (var j = 0; j < $scope.filterByActivities.length; j++) {
                        dt = null;
                        tempActivityIdString = $scope.filterByActivities[j].ActivityName.split(' ').join('');
                        dt = global.getMatchedPropertyByProperty(tryoutData[i].ActivityMeasurements, 'ActivityId', $scope.filterByActivities[j].PBActivityId, null);
                        if (dt != null) {
                            row[tempActivityIdString] = dt.MeasuredValue;
                            row[tempActivityIdString + "_EvalScore"] = dt.EvaluationPoint;
                            row[tempActivityIdString + "_Rank"] = dt.ActivityRank;
                        }
                        else {
                            row[tempActivityIdString] = "";
                            row[tempActivityIdString + "_EvalScore"] = "";
                            row[tempActivityIdString + "_Rank"] = "";
                        }
                        if (i === 0) {
                            colStyles[tempActivityIdString] = { columnWidth: 35 };
                            colStyles[tempActivityIdString + "_Rank"] = { columnWidth: 29 };
                        }

                    }

                    //finally push in rows in plugins's desired format
                    rows.push(row);
                }

                var colLength = playerGridColumns.length;
                var paperSize = 'a0';
                if (colLength < 21) {
                    paperSize = 'a4';
                }
                else if (colLength < 31) {
                    paperSize = 'a3';
                }
                else if (colLength < 41) {
                    paperSize = 'a2';
                }
                else if (colLength < 51) {
                    paperSize = 'a1';
                }
                $scope.printPdfDate = moment.utc($scope.startDateOnPlayer).format("MM/DD/YYYY");

                if ($scope.eventLocation == null) {
                    $scope.printPdfLocation = '';
                } else {
                    $scope.printPdfLocation = $scope.eventLocation;
                }

                if ($scope.printPdfDate == null) {
                    $scope.printPdfDate = '';
                }

                //var imageData = $scope._org.Logo;

                //var imageData = "data:image/png;base64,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'";


                var pLogo = globalImg.ppn64BaseLogo;
                //powered by text position calculation

                var pdfRowCnt = tryoutData.length;
                var totalRowHeight = (10 * 33) + 300; // 33 is minimum height of a row. 300 some random fixes for the different height


                // Only pt supported (not mm or in)
                var pdf = new jsPDF('l', 'pt', paperSize);
                var pageHeight = Math.round(pdf.internal.pageSize.height);
                var pageWidth = Math.round(pdf.internal.pageSize.width);

                pdf.autoTable(columns, rows, {
                    cellPadding: 0,
                    styles: { fontSize: 8, overflow: 'linebreak' },
                    lineWidth: 0.1,
                    fontStyle: 'normal', // normal, bold, italic, bolditalic
                    halign: 'left', // left, center, right
                    valign: 'middle', // top, middle, bottom
                    columnWidth: '50', // 'auto', 'wrap' or a number
                    theme: 'grid',
                    margin: { top: 115, left: 'auto' },
                    pageBreak: 'auto',
                    createdHeaderCell: function (cell, data) {
                        cell.styles.textColor = [255, 255, 255];
                    },
                    drawHeaderCell: function (cell, data) {
                        pdf.setFillColor(62, 147, 201);
                    },
                    columnStyles: colStyles,
                    createdCell: function (cell, data) {

                        if (rowArryList.indexOf(data.column.index) != -1) {
                            var dbt = null;
                            for (var i = 0; i < _tryoutReportPlayers.length; i++) {
                                for (var j = 0; j < $scope.filterByActivities.length; j++) {
                                    dbt = null;
                                    tempActivityIdString = $scope.filterByActivities[j].ActivityName.split(' ').join('');
                                    dbt = global.getMatchedPropertyByProperty(tryoutData[i].ActivityMeasurements, 'ActivityId', $scope.filterByActivities[j].PBActivityId, null);

                                    if (data.row.raw[tempActivityIdString + "_EvalScore"] == dbt.EvaluationPoint && cell.raw == dbt.EvaluationPoint) {

										if (dbt.ColorCode) {

											var tempList = [];
											tempList.push(hexToRgb(dbt.ColorCode).r);
											tempList.push(hexToRgb(dbt.ColorCode).g);
											tempList.push(hexToRgb(dbt.ColorCode).b);
											cell.styles.fillColor = tempList; // hexToRgb(dbt.ColorCode);
											
                                            cell.styles.textColor = "#FFFFFF";
                                        }
                                    }
                                }
                            }
                        }
                    },
                    beforePageContent: function (data) {

                        //orgname
                        pdf.setFontType("bold");
                        pdf.setFontSize(18);
                        pdf.text($scope._org.Name, 40, 30);

                        //date
                        pdf.setFontType("normal");
                        pdf.setFontSize(12);
                        pdf.setTextColor(120, 117, 117);
                        pdf.text($scope.printPdfDate.toUpperCase(), 40, 60);

                        //event name
                        pdf.setFontType("normal");
                        pdf.setFontSize(13);
                        pdf.setTextColor(78, 76, 76);
                        pdf.text($scope.eventTitle.toUpperCase(), 40, 78);


                        //location
                        pdf.setFontType("normal");
                        pdf.setFontSize(12);
                        pdf.setTextColor(120, 117, 117);
                        pdf.text($scope.printPdfLocation.toUpperCase(), 40, 94);
                        //pdf.text("Location", 40, 94);

                        //powered by
                        pdf.setFontType("normal");
                        pdf.setFontSize(13);
                        pdf.setTextColor(120, 117, 117);
                        pdf.text("Powered by : : Peak Performance Network", pageWidth - 600, pageHeight - 100);

                        pdf.addImage(pLogo, 'JPEG', pageWidth - 335, pageHeight - 125, 40, 40);

                    }

                });

				pdf.save($scope.eventTitle + ' Tryout Report.pdf')

            }

            var generateExcelForTryoutPlayerData = function (tryoutData) {
                // column header
                var columns = [];
                for (var i = 0; i < playerGridColumns.length; i++) {
                    columns.push({
                        title: playerGridColumns[i].title,
                        dataKey: playerGridColumns[i].id,
                        autoWidth: true
                    });
                }

                // tryout player data
                var rows = [];
                var row = null;
                var dt = null;

                row = {};
                row.cells = [];
                for (var i = 0; i < columns.length; i++) {
                    row.cells.push({ value: columns[i].title, background: "#F3F3F3" });
                }
                rows.push(row);

                for (var i = 0; i < tryoutData.length; i++) {

                    row = {};
                    row.cells = [];
                    row.cells.push({ value: tryoutData[i].PlayerName });
                    row.cells.push({ value: (tryoutData[i].BirthDate) ? moment.utc(tryoutData[i].BirthDate).format("MM/DD/YYYY") : "" });
                    row.cells.push({ value: (tryoutData[i].GradYear) ? tryoutData[i].GradYear : "" });
                    row.cells.push({ value: (tryoutData[i].UserEmail) ? tryoutData[i].UserEmail : "" });
                    row.cells.push({ value: (tryoutData[i].PhoneNumber) ? global.getFormattedPhoneNumber(tryoutData[i].PhoneNumber) : "" });

                    for (var j = 0; j < $scope.filterByActivities.length; j++) {
                        dt = null;
                        dt = global.getMatchedPropertyByProperty(tryoutData[i].ActivityMeasurements, 'ActivityId', $scope.filterByActivities[j].PBActivityId, null);
                        if (dt != null) {
                            //row.cells.push({ value: parseFloat(dt.MeasuredValue) });
                            row.cells.push({ value: parseFloat((dt.MeasuredValue).replace(/\,/g, '')) }); // Done to remove comma (,) to prevent formatting issue during parseFloat

                            if (dt.EvaluationPoint && dt.EvaluationPoint >= 0) {
                                if (dt.ColorCode && dt.ColorCode != "") {
                                    row.cells.push({ value: parseFloat(dt.EvaluationPoint), background: dt.ColorCode.toString(), color: "#FFFFFF" });
                                } else {
                                    row.cells.push({ value: parseFloat(dt.EvaluationPoint), background: dt.ColorCode.toString() });
                                }
                            } else {
                                row.cells.push({ value: parseFloat(dt.EvaluationPoint) });
                            }
                            row.cells.push({ value: parseInt(dt.ActivityRank) });
                        }
                        else {
                            row.cells.push({ value: "" });
                            row.cells.push({ value: "" });
                            row.cells.push({ value: "" });
                        }
                    }

                    row.cells.push({ value: (tryoutData[i].AverageRanking !== null) ? tryoutData[i].AverageRanking : "" });

                    //finally push in rows in plugins's desired format
                    rows.push(row);
                }

                var workbook = new kendo.ooxml.Workbook({
                    sheets: [
                        {
                            freezePane: {
                                rowSplit: 1
                            },
                            columns: columns,
                            title: "Program Report",
                            rows: rows
                        }
                    ]
                });

                kendo.saveAs({
					dataURI: workbook.toDataURL(),
					fileName: $scope.eventTitle +" Program Report.xlsx"
                });

            }

            //var generateExcelForTryoutPlayerData = function (tryoutData) {
            //    // column header
            //    var columns = [];
            //    for (var i = 0; i < playerGridColumns.length; i++) {
            //        columns.push({
            //            title: playerGridColumns[i].title,
            //            dataKey: playerGridColumns[i].id,
            //            autoWidth: true
            //        });
            //    }

            //    // tryout player data
            //    var rows = [];
            //    var row = null;
            //    var dt = null;

            //    row = {};
            //    row.cells = [];
            //    for (var i = 0; i < columns.length; i++) {
            //        row.cells.push({ value: columns[i].title, background: "#F3F3F3" });
            //    }
            //    rows.push(row);

            //    for (var i = 0; i < tryoutData.length; i++) {

            //        row = {};
            //        row.cells = [];
            //        row.cells.push({ value: tryoutData[i].PlayerName });
            //        row.cells.push({ value: (tryoutData[i].BirthDate) ? moment.utc(tryoutData[i].BirthDate).format("MM/DD/YYYY") : "" });
            //        row.cells.push({ value: (tryoutData[i].GradYear) ? tryoutData[i].GradYear : "" });
            //        row.cells.push({ value: (tryoutData[i].UserEmail) ? tryoutData[i].UserEmail : "" });
            //        row.cells.push({ value: (tryoutData[i].PhoneNumber) ? global.getFormattedPhoneNumber(tryoutData[i].PhoneNumber) : "" });

            //        for (var j = 0; j < $scope.filterByActivities.length; j++) {
            //            dt = null;
            //            dt = global.getMatchedPropertyByProperty(tryoutData[i].ActivityMeasurements, 'ActivityId', $scope.filterByActivities[j].PBActivityId, null);
            //            if (dt != null) {
            //                row.cells.push({ value: dt.MeasuredValue });
            //                if (dt.EvaluationPoint && dt.EvaluationPoint >= 0) {
            //                    row.cells.push({ value: dt.EvaluationPoint, background: dt.ColorCode.toString() });
            //                } else {
            //                    row.cells.push({ value: dt.EvaluationPoint });
            //                }
            //                row.cells.push({ value: dt.ActivityRank });
            //            }
            //            else {
            //                row.cells.push({ value: "" });
            //                row.cells.push({ value: "" });
            //                row.cells.push({ value: "" });
            //            }
            //        }

            //        row.cells.push({ value: (tryoutData[i].AverageRanking !== null) ? tryoutData[i].AverageRanking : "" });

            //        //finally push in rows in plugins's desired format
            //        rows.push(row);
            //    }

            //    var workbook = new kendo.ooxml.Workbook({
            //        sheets: [
            //            {
            //                freezePane: {
            //                    rowSplit: 1
            //                },
            //                columns: columns,
            //                title: "Program Report",
            //                rows: rows
            //            }
            //        ]
            //    });

            //    kendo.saveAs({
            //        dataURI: workbook.toDataURL(),
            //        fileName: "ProgramReport.xlsx"
            //    });

            //}

            var getTryoutPlayerDataForPdf = function (exportType) {
                var filterOptions = {
                    EventMetaId: $scope.eventMetaId,
                    ActivityIds: filteredActivityIds.toString(),
                    Page: 1,
                    PageSize: 10,
                    Dir: "",
                    Field: "",
                    ShowAll: 1,
                    ShowAllPlayer: $scope._showllAllPlayerFlag
                };

                API.getWithParams('/report/TryoutReportPlayerGet', filterOptions, { ShowLoader: true }).then(function (data) {
                    data = data.Data;
                    if (data) {
                        if (exportType === 'pdf') {

                             _tryoutReportPlayers = data.TryoutReportPlayers;
                            generatePdfForTryoutPlayerData(data.TryoutReportPlayers);
                        }
                        else if (exportType === 'excel') {
                            generateExcelForTryoutPlayerData(data.TryoutReportPlayers);
                        }
                    }
                });
            }

            $scope.pdfReportTryoutPlayers = function () {
                getTryoutPlayerDataForPdf("pdf");
            }

            $scope.exportToExcel = function () {
                getTryoutPlayerDataForPdf("excel");
            }

            $scope.TryOutRptPlayerLstCloseBtn = function () {
                global.slideModalShow('#TryOutRptPlayerLst', '.page-header', 'L');
                $('#TryOutRptPlayerLst.popupSlide').removeAttr('size');
            };

            $scope.TryOutRptPlayerLstCompExp = function () {
                global.slideModalMinMax('#TryOutRptPlayerLst', '.page-header', 'L');
            };

            $scope.PublicProfileCloseBtn = function () {
                global.slideModalShow('#PublicProfile', '.page-header');
            }

            $scope.PublicProfileCompExp = function () {
                global.slideModalMinMax('#PublicProfile', '.page-header');

            }

            //***********Player List Report Section End*********************//


        }]);


})(angular.module('AdminCoachModuleSPA'));