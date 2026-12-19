
(function (module) {

    module.controller("ActivityReportCtrl", ['$scope', 'API', '$window', function ($scope, API, $window) {

        $window.document.title = "Activity Report";
        $scope.filter = {
            StartDate: moment().add(-30, 'days').format('MM/DD/YYYY'),
            EndDate: moment().format('MM/DD/YYYY'),
            ActivityTypeId: 0,
            ActivityId: 0
        };
        $scope._lookup = {
            ActivityTypeList: []
        };

        $scope.activityLookupOptions = {
            filter: "contains",
            dataTextField: "ActivityName",
            dataValueField: "PBActivityId",
            dataSource: {
                serverFiltering: true,
                transport: {
                    read: function (e) {
                        var params = {
                            OrganizationId: 0,
                            PBActivityTypeId: 0,
                            PageNumber: 1,
                            PageSize: 50,
                            SearchText: '',
                            Field: 'ActivityName',
                            Dir: 'asc'
                        };
                        var allActivities = { ActivityName: "All", ActivityId: 0 };

                        if (e.data.filter && e.data.filter.filters[0]) {
                            params.SearchText = e.data.filter.filters[0].value || "";
                        }

                        API.getWithParams('/activitybuilder/GetLookup', params).then(function (data) {                            
                            if (data['Data']['Activities']) {
                                data.Data.Activities.unshift(allActivities);
                                e.success(data['Data']['Activities']);
                            }
                            else {
                                e.success([{ ActivityName: "All", ActivityId: 0 }]);
                            }
                        });
                    }
                }
            }
        };


        var getActivityTypeList = function () {
            API.get('/Ddl/GetActivityTypes/0').then(function (data) {
                if (data) {
                    $scope._lookup.ActivityTypeList = data;
                }
            });
        };
        getActivityTypeList();

        $scope.activityReportGridOptions = {
            dataSource: {
                schema: {
                    data: function (data) {
                        return data["ActivityListReport"];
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
                        var filterOptions = {
                            PageNumber: e.data.page,
                            PageSize: e.data.pageSize,
                            SortField: field,
                            SortOrder: dir,
                            PBActivityTypeId: $scope.filter.ActivityTypeId || 0,
                            PBActivityId: $scope.filter.ActivityId || 0,
                            FromDate: $scope.filter.StartDate || null,
                            ToDate: $scope.filter.EndDate || null
                        };

                        API.getWithParams('/ActivityBuilder/GetActivityReport', filterOptions).then(function (data) {
                            e.success(data["Data"]);
                        }, function (err) {
                            e.success({ ActivityListReport: [], Pagination: { TotalRecords: 0 } });
                        });
                    }
                },
                pageSize: 20,
                serverPaging: true,
                serverSorting: true
            },
            rowTemplate: kendo.template($("#activityRowTemplate").html()),
            sortable: true,
            pageable: true,
            columns: [{
                title: "Activity Name",
                field: "ActivitymName",
                width: "25%"
            }, {
                title: "Activity Type",
                field: "ActivityTypeName",
                width: "15%"
            }, {
                title: "# of times performed",
                field: "TimesPerformed",
                width: "15%"
            }, {
                title: "Total Reps",
                field: "TotalReps",
                width: "15%"
            }, {
                title: "Avg Reps",
                field: "AverageReps",
                width: "15%"
            }, {
                title: "Avg Measurement",
                field: "AverageMeasurement",
                width: "15%"
            }]
        };

        $scope._searchActivity = function () {
            try {
                $scope.activityReportGrid.dataSource.read();
            } catch (e) {

            }
        };

    }]);

})(angular.module('PlayerModuleSPA'));