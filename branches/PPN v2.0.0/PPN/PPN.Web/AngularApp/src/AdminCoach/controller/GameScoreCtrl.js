
angular.module('AdminCoachModuleSPA').controller('GameScoreCtrl', ['$scope', 'API', '$compile', '$window', '$rootScope', '$location', 'blockUI', '$timeout', function ($scope, API, $compile, $window, $rootScope, $location, blockUI, $timeout) {


    var commonBlock = blockUI.instances.get('commonBlockUI');
    commonBlock.start('Requesting..');

    $scope.listf = [];
    var path;
    var init = function () {
        path = $location.search();
    };
    init();

    var initialTab = null;

    if (typeof path.gametitle !== 'undefined' && path.gametitle !== null && path.gametitle !== '') {
        $scope.GameTitle = path.gametitle;
    }

    $scope.dyanamicObj = {};

    $scope.dyanamicObj = [

        {
            Statisticsid: '',
            Statistics: [{
                Id: '',
                Name: '',
                Value: "",
            }]

        },

         {
             Statisticsid: '',
             Statistics: [{
                 Id: '',
                 Name: '',
                 Value: "",
             }]
         },

    ];

    $scope.FinalArray = [];

    $scope.Statisticsmodel = { Id: '', Name: '', Value: '' };
    $scope.Statisticslst = [];

    $scope.dyanamicObjmodel = {
        Statisticsid: '',
        Statistics: []
    };

    $scope.StatisticListArray = [];

    $scope.StatisticList = null;

    var GetStatisticList = function (playingCatagoryId) {
        API.get('/OrgSettings/GetOrgTeamStatistics/' + playingCatagoryId).then(function (data) {
            $scope.StatisticList = [];
            $scope.StatisticList = data


            angular.forEach($scope.StatisticList, function (item, $index) {
                if ($index === 0) {
                   // initialTab = $scope.StatisticList[$index].StatTypeId;
                   // getInitialId(initialTab);
                }
            });

            //funtest();
        });
    }
    GetStatisticList(1);

    var template = "";


    var funtest = function () {
       
        function async(fn, item, callback) {
            setTimeout(function () {
                fn(item);
                callback();
            }, 2000);
        }

        function fn(item) {

            var newModelOVj = {

                Statisticsid: '',
                Statistics: []
               
            };

            newModelOVj.Statisticsid = item.StatTypeId;

            var thisTab = '#gameTab' + item.StatTypeId;
            var thisTabPanel = '#gameTabBody' + item.StatTypeId;
            var selectedStatistic = null;
            template = "";

            $scope.obj = {};

            angular.forEach(item.GameStatistics, function (itemSelectedStatistic) {
                if (itemSelectedStatistic.IsChecked === true) {
                    var newmodel = {};
                    newmodel.Id = itemSelectedStatistic.Id;
                    newmodel.Name = itemSelectedStatistic.Value;
                    newmodel.Value = '';
                    newModelOVj.Statistics.push(newmodel);
                }
            });

            $scope.FinalArray.push(newModelOVj);

            var objb = $scope.FinalArray.filter(function (obj) {
                return obj.Statisticsid === item.StatTypeId;
            })[0];

            var template = '<div ng-repeat="item in itemstt"><span>{{item.Name}}<input ng-model="item.Value" type="text"><br/></div>';

            setTimeout(function () {
                var element = $(thisTabPanel).html('').append(template);
                $compile(element.contents())($scope);
            }, 200);
            $scope.itemstt = objb.Statistics;

            $('.gameScoreTablist').removeClass('select-tab');
            $(thisTab).addClass('select-tab');


            $('.gameScoreTabBody').removeClass('show-tab');
            $(thisTabPanel).addClass('show-tab');

        }
        angular.forEach($scope.StatisticList, function (item, $index) {

            async(fn, item, function () {
                
            });

        });

    };

   

    $scope.listf = $scope.FinalArray;

    alert(JSON.stringify($scope.listf));


    var funalltalallTab = function (item) {
      

        $scope.dyanamicObjmodel.Statisticsid = item.StatTypeId;

        var thisTab = '#gameTab' + item.StatTypeId;
        var thisTabPanel = '#gameTabBody' + item.StatTypeId;
        var selectedStatistic = null;
        template = "";

        //angular.forEach($scope.StatisticList, function (item) {
        //    if (item.StatTypeId === Id) {
        //        selectedStatistic = item;
        //    }
        //});

        $scope.obj = {};

        angular.forEach(item.GameStatistics, function (itemSelectedStatistic) {
            if (itemSelectedStatistic.IsChecked === true) {
                var newmodel = {};
                newmodel.Id = itemSelectedStatistic.Id;
                newmodel.Name = itemSelectedStatistic.Value;
                newmodel.Value = '';
                $scope.dyanamicObjmodel.Statistics.push(newmodel);

            }
        });

        $scope.FinalArray.push($scope.dyanamicObjmodel);
        var objb = $scope.FinalArray.filter(function (obj) {
            return obj.Statisticsid === item.StatTypeId;
        })[0];



        var template = '<div ng-repeat="item in itemstt"><span>{{item.Name}}<input ng-model="item.Value" type="text"><br/></div>';

        setTimeout(function () {
            var element = $(thisTabPanel).html('').append(template);
            $compile(element.contents())($scope);
        }, 0);
        $scope.itemstt = objb.Statistics;

        $('.gameScoreTablist').removeClass('select-tab');
        $(thisTab).addClass('select-tab');


        $('.gameScoreTabBody').removeClass('show-tab');
        $(thisTabPanel).addClass('show-tab');
    }


    var getInitialId = function (Id) {

        $scope.dyanamicObjmodel.Statisticsid = Id;

        var thisTab = '#gameTab' + Id;
        var thisTabPanel = '#gameTabBody' + Id;
        var selectedStatistic = null;
        template = "";

        angular.forEach($scope.StatisticList, function (item) {
            if (item.StatTypeId === Id) {
                selectedStatistic = item;
            }
        });

        $scope.obj = {};

        angular.forEach(selectedStatistic.GameStatistics, function (itemSelectedStatistic) {
            if (itemSelectedStatistic.IsChecked === true) {
                var newmodel = {};
                newmodel.Id = itemSelectedStatistic.Id;
                newmodel.Name = itemSelectedStatistic.Value;
                newmodel.Value = '';
                $scope.dyanamicObjmodel.Statistics.push(newmodel);

                //template += '<span>' + itemSelectedStatistic.Value + '</span><input type="text" ng-model="' + itemSelectedStatistic.Value + '"/><br/>';

            }
        });

        //  alert(JSON.stringify($scope.dyanamicObjmodel));

        $scope.FinalArray.push($scope.dyanamicObjmodel);

        var index = null;

        var objb = $scope.FinalArray.filter(function (obj) {
            return obj.Statisticsid === Id;
        })[0];


        //alert(JSON.stringify(objb));
        //angular.forEach($scope.FinalArray, function (itemn,$index) {
        //    if (itemn.Statisticsid == Id)
        //    {
        //        index = $index;
        //    }

        //});

        var template = '<div ng-repeat="item in itemstt"><span>{{item.Name}}<input ng-model="item.Value" type="text"><br/></div>';

        setTimeout(function () {
            var element = $(thisTabPanel).html('').append(template);
            $compile(element.contents())($scope);
        }, 0);
        $scope.itemstt = objb.Statistics;

        $('.gameScoreTablist').removeClass('select-tab');
        $(thisTab).addClass('select-tab');


        $('.gameScoreTabBody').removeClass('show-tab');
        $(thisTabPanel).addClass('show-tab');

    }

    $scope.gameTabControl = function gameTabControl(Id) {
        console.log(Id);
        var thisTab = '#gameTab' + Id;
        var thisTabPanel = '#gameTabBody' + Id;

        //var selectedStatistic = null;
        //template = "";

        //angular.forEach($scope.StatisticList, function (item) {
        //    if (item.StatTypeId === Id) {
        //        selectedStatistic = item;
        //    }
        //});

        //angular.forEach(selectedStatistic.GameStatistics, function (itemSelectedStatistic) {
        //    if (itemSelectedStatistic.IsChecked === true) {
        //        template += '<span>' + itemSelectedStatistic.Value + '</span><input type="text" ng-model="' + itemSelectedStatistic.Value + '"/><br/>';
        //    }
        //});


        //$(thisTabPanel).html('');
        //$(thisTabPanel).append(template);


        $('.gameScoreTablist').removeClass('select-tab');
        $(thisTab).addClass('select-tab');


        $('.gameScoreTabBody').removeClass('show-tab');
        $(thisTabPanel).addClass('show-tab');
    }





    //$scope.getAllData = function (Id) {

    //    alert(Id);
    //    //template = "";
    //    //alert(Id);
    //    //angular.forEach($scope.StatisticList, function (item) {
    //    //    if (item.StatTypeId === Id) {
    //    //        selectedStatistic = item;
    //    //    }
    //    //});

    //    //angular.forEach(selectedStatistic.GameStatistics, function (itemSelectedStatistic) {
    //    //    if (itemSelectedStatistic.IsChecked === true) {
    //    //        template += '<span>' + itemSelectedStatistic.Value + '</span><input type="text" ng-model="' + itemSelectedStatistic.Value + '"/><br/>';
    //    //    }
    //    //});
    //    //alert(template);

    //    //$('#gameTab' + Id).html('');
    //    //$('#gameTab' + Id).append(template);
    //};



    $scope.saveAllData = function () {


        alert(JSON.stringify($scope.FinalArray));
    };

    $timeout(function () {

        commonBlock.stop();
        //   isBlockEnabled = false;

    }, 1000);



}]);
