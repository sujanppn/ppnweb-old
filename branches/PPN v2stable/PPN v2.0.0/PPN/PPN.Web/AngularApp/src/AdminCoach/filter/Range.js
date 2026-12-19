

(function (module) {

    module.filter('range', function () {

        return function (input, min, max) {
            min = parseInt(min); //Make string input int
            max = parseInt(max);
            for (var i = min; i < max; i++)
                input.push(i);
            return input;
        };

    });

    //module.filter('phoneNumber', function () {

    //    return function (input) {
    //        return global.getFormattedPhoneNumber(input);
    //    };

    //});

})(angular.module('AdminCoachModuleSPA'));