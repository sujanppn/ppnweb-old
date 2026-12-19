/*
    FileName: PlayerReportHub.js
    CreatedBy: Abin Karmacharya
    CreatedDate: 2015-09-09
    copyright @ppnsports.com 2015
*/
var app = angular.module("ReportsModule", []);

app.controller("PlayerReportHubCtrl", ['$scope', 'API', function ($scope, API) {

    var _orgId = localStorage._OrgId;
    $scope.isValidOrg = true;
    if (_orgId === undefined || _orgId === null || _orgId === 0) {
        _orgId = 0;
        $scope.isValidOrg = false;
    }

    var getPlayerList = function () {
        $scope.playerGrid_kOptions = {
            dataSource: {
                schema: {
                    data: function (data) {
                        $scope._pTrackerList = data["PlayerTracker"];
                        return data["PlayerTracker"];
                    },
                    total: function (data) {
                        return data["Pagination"].TotalRecords;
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
                        var requestData = {
                            Page: e.data.page,
                            PageSize: e.data.pageSize,
                            FilterType: "",
                            OrganizationId: _orgId,
                            Dir: dir,
                            Field: field,
                            SeasonTeamId: 0,
                            PlayerName: ""
                        };

                        API.getWithParams("/organization/GetPlayerTracker", requestData, { ShowLoader: true }).then(function (data) {
                            e.success(data);
                        });
                    }
                },
                pageSize: 20,
                serverPaging: true,
                serverSorting: true
            },
            pageable: true,
            sortable: true,
            groupable: false,
            pageSize: 20,
            columns: [
                { field: "", title: "", width: "5%" },
                { field: "PlayerName", title: "Player Name", width: "12%", headerTemplate: '<span kendo-tooltip k-content="\'Player Name\'">Player Name</span>' },
                { field: "JerseyNumber", title: "Number", width: "5%", headerTemplate: '<span kendo-tooltip k-content="\'Jersey Number\'">Number</span>' },
                { field: "SeasonTeamName", title: "Team Name", width: "12%", headerTemplate: '<span kendo-tooltip k-content="\'Team Name\'">Team Name</span>' },
                { field: "ContractStatus", title: "Contract Status", width: "6%", headerTemplate: '<span kendo-tooltip k-content="\'Contract Status\'">Contract Status</span>' },
                { field: "Gender", title: "Gender", width: "4.5%", headerTemplate: '<span kendo-tooltip k-content="\'Gender\'">Gender</span>' },
                { field: "BirthDate", title: "Birth Date", width: "8%", headerTemplate: '<span kendo-tooltip k-content="\'Birth Date\'">Birth Date</span>' },
                { field: "GraduationYear", title: "Graduation", width: "5%", headerTemplate: '<span kendo-tooltip k-content="\'Graduation Year\'">Graduation</span>' },
                { field: "AvailStateName", title: "Available", width: "8%", headerTemplate: '<span kendo-tooltip k-content="\'Available\'">Available</span>' },
                { field: "EligibleTeams", title: "Eligible Teams", width: "9%", headerTemplate: '<span kendo-tooltip k-content="\'Eligible Teams\'">Eligible Teams</span>' },
                { field: "PreferredPosition", title: "Positions", width: "5%", headerTemplate: '<span kendo-tooltip k-content="\'Preferred Positions\'">Positions</span>' },
                { field: "Evaluation", title: "Evaluation", width: "5.5%", headerTemplate: '<span kendo-tooltip k-content="\'Evaluation\'">Evaluation</span>' }
            ],
            rowTemplate: function (dataItem) {
                var profileImg = dataItem.UserProfileImage;
                if (dataItem.UserProfileImage == null || dataItem.UserProfileImage === "") {
                    profileImg = baseURL + "/Content/assets/images/ppn/user.jpg";
                }

                if (dataItem['Evaluation'] !== undefined && dataItem['Evaluation'] !== null) {
                    dataItem['Evaluation'] = Math.round(dataItem['Evaluation'] * 100) / 100;
                }

                var positionObj = "";
                var teamObj = "";
                var birthDate = moment(dataItem["BirthDate"]).format("MM/DD/YYYY");

                var template =
                "<tr class='assignment-table-row1 coach-details-tbl k-master-row'>" +
                "<td class='k-hierarchy-cell kendo-row-count text-center'><img class='img-thumbnail' width='90%' src='" + profileImg + "' alt=''/></td>" +
                "<td class='align-left' ng-click='getPublicProfile(" + dataItem.UserId + ")'><a href='' title='View Profile'>{{dataItem['PlayerName']}}</a></td>" +
                "<td style='text-align:center;'>{{dataItem['JerseyNumber']}}</td>" +
                "<td>{{dataItem['SeasonTeamName']}}</td>" +
                "<td style='text-align:center;'>{{dataItem['ContractStatus']}}</td>" +
                "<td style='text-align:center;'>{{dataItem['Gender']}}</td>" +
                "<td style='text-align:center;'>" + birthDate + "</td>" +
                "<td style='text-align:center;'>{{dataItem['GraduationYear']}}</td>" +
                "<td style='text-align:center;'>{{dataItem['AvailStateName']}}</td>" +
                "<td><span title=''></span></td>" +
                "<td><span title=''></span></td>" +
                "<td style='text-align:center;'>{{dataItem['Evaluation']}}</td>" +
                "</tr>";
                return template;
            }
        }
    };

    getPlayerList();

}]);