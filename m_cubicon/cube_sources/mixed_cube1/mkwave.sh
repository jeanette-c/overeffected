#!/bin/bash
sed -n "26,153"p $1 >out.log
LINCNT=`wc -l out.log | awk '{ print $1 }'`
I=1
RESULT=0
while [[ $I -le $LINCNT ]]; do
	VALUE=`sed -n ${I}p out.log`
	echo "Line ${I} is ${VALUE}"
	RESULT=`echo "${RESULT} + ${VALUE}" | bc -l`
	let I=I+1;
done
echo "Result is: ${RESULT}"
FAC=`echo "1.0 / ${RESULT}" | bc -l`
echo "Total amplitude: ${RESULT}, factor: ${FAC}"
I=1
while [[ $I -le $LINCNT ]]; do
	VALUE=`sed -n ${I}p out.log`
	NEWVAL=`echo "${VALUE} * ${FAC}" | bc -l`
	echo "${NEWVAL}" >>out-$1
	let I=I+1;
done
rm out.log
